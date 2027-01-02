defmodule Jido.Connect.SanitizerTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{CredentialLease, Sanitizer}

  test "redacts sensitive keys for telemetry and transport profiles" do
    value = %{
      :access_token => "secret-token",
      :api_token => "secret-api-token",
      "client_secret" => "secret-client",
      "x-hub-signature-256" => "sha256=secret-signature",
      nested: %{refresh_token: "secret-refresh", ok: true}
    }

    assert %{
             :access_token => "[redacted]",
             :api_token => "[redacted]",
             "client_secret" => "[redacted]",
             "x-hub-signature-256" => "[redacted]",
             nested: %{refresh_token: "[redacted]", ok: true}
           } = Sanitizer.sanitize(value, :telemetry)

    assert %{
             "access_token" => "[redacted]",
             "api_token" => "[redacted]",
             "client_secret" => "[redacted]",
             "nested" => %{"refresh_token" => "[redacted]", "ok" => true},
             "x-hub-signature-256" => "[redacted]"
           } = Sanitizer.sanitize(value, :transport)
  end

  test "bounds large values and converts transport payloads to public-safe shapes" do
    sanitized =
      Sanitizer.sanitize(
        %{
          tuple: {:ok, :value},
          payload: String.duplicate("a", 20),
          values: Enum.to_list(1..5)
        },
        :transport,
        max_binary: 8,
        max_collection: 3
      )

    assert sanitized["tuple"] == %{"__type__" => "tuple", "items" => ["ok", "value"]}
    assert sanitized["payload"] == "aaaaaaaa...[truncated 12 bytes]"
    assert sanitized["values"] == [1, 2, 3, "[truncated 2 items]"]
  end

  test "summarizes credential lease structs without exposing credential material" do
    lease =
      CredentialLease.new!(%{
        connection_id: "conn_1",
        expires_at: DateTime.add(DateTime.utc_now(), 60, :second),
        fields: %{access_token: "secret-token"},
        metadata: %{private_key: "secret-key", installation_id: 1}
      })

    sanitized = Sanitizer.sanitize(lease, :transport)

    assert sanitized["connection_id"] == "conn_1"
    assert sanitized["fields"] == "[redacted]"
    assert sanitized["metadata"]["private_key"] == "[redacted]"
    refute inspect(sanitized) =~ "secret-token"
    refute inspect(sanitized) =~ "secret-key"
  end

  test "truncates text at a UTF-8 character boundary" do
    for profile <- [:telemetry, :transport] do
      # "é" is two bytes, so the byte limit falls inside it and the whole character is dropped.
      truncated =
        Sanitizer.sanitize(String.duplicate("a", 7) <> "é" <> "bc", profile, max_binary: 8)

      assert truncated == "aaaaaaa...[truncated 4 bytes]"
      assert String.valid?(truncated)

      # "€" is three bytes; a cut after any of its bytes keeps valid UTF-8.
      for limit <- 1..3 do
        assert String.valid?(Sanitizer.sanitize("€€", profile, max_binary: limit))
      end
    end

    assert Sanitizer.sanitize("aé", :transport, max_binary: 3) == "aé"

    assert {:ok, _} =
             Jason.encode(Sanitizer.sanitize(%{"v" => String.duplicate("é", 300)}, :transport))
  end
end
