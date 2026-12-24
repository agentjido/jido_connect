defmodule Jido.Connect.ErrorFollowupsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Connection, CredentialLease, Error}

  describe "Error.to_map/1 recovery fields" do
    test "missing-scope auth errors expose connection_id and missing_scopes" do
      map = Error.to_map(Error.missing_scopes("conn_1", ["admin:org"]))

      assert %{
               type: :auth_error,
               reason: :missing_scopes,
               details: %{},
               connection_id: "conn_1",
               missing_scopes: ["admin:org"]
             } = map
    end

    test "provider errors expose provider and status without secrets" do
      map =
        Error.to_map(
          Error.provider("GitHub API request failed",
            provider: :github,
            status: 503,
            details: %{access_token: "secret-token"}
          )
        )

      assert %{type: :provider_error, provider: :github, status: 503, retryable?: true} = map
      refute inspect(map) =~ "secret-token"
    end

    test "execution errors expose phase" do
      assert %{type: :execution_error, phase: :timeout, retryable?: true} =
               Error.to_map(Error.execution("timed out", phase: :timeout))
    end

    test "other errors keep the original key set" do
      assert Error.to_map(Error.validation("bad")) |> Map.keys() |> Enum.sort() ==
               Enum.sort([
                 :type,
                 :class,
                 :message,
                 :reason,
                 :delivery,
                 :action_risk,
                 :details,
                 :retryable?,
                 :retry_guidance
               ])
    end
  end

  describe "CredentialLease.from_connection/3 errors" do
    test "returns a sanitized ValidationError naming the invalid field" do
      connection =
        Connection.new!(%{
          id: "conn_1",
          provider: :github,
          profile: :user,
          tenant_id: "tenant_1",
          owner_type: :user,
          owner_id: "user_1",
          status: :connected,
          scopes: ["repo"]
        })

      assert {:error, %Error.ValidationError{} = error} =
               CredentialLease.from_connection(connection, %{access_token: "secret-token"})

      assert error.reason == :invalid_credential_lease
      assert [%{path: [:expires_at], message: message} | _] = error.details.errors
      assert is_binary(message)

      assert %{type: :validation_error, reason: :invalid_credential_lease} = Error.to_map(error)
      refute inspect(error) =~ "secret-token"
      refute inspect(Error.to_map(error)) =~ "secret-token"
    end
  end
end
