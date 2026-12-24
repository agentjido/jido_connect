defmodule Jido.Connect.AccountSetupTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{AccountSetup, Error}
  alias Jido.Connect.AccountSetup.Credential

  defmodule Provider do
    @behaviour AccountSetup

    @impl true
    def authorize_url(opts), do: "https://provider.example/authorize?" <> URI.encode_query(opts)

    @impl true
    def exchange_code(_code, opts) do
      send(Keyword.fetch!(opts, :test_pid), :exchanged)
      {:ok, %Credential{fields: %{access_token: "secret"}, scopes: ["read"]}}
    end

    @impl true
    def start_device(_opts) do
      {:ok,
       %{
         device_code: "secret-device-code",
         user_code: "USER-CODE",
         verification_uri: "https://provider.example/device",
         expires_in: 120,
         interval: 5
       }}
    end

    @impl true
    def poll_device(_device_code, opts) do
      send(Keyword.fetch!(opts, :test_pid), :polled)
      {:pending, :slow_down}
    end
  end

  defmodule KeyProvider do
    @behaviour AccountSetup

    @impl true
    def import_key("valid-key", _opts),
      do: {:ok, %Credential{fields: %{api_key: "valid-key"}, scopes: ["read"]}}

    def import_key("revoked-key", _opts),
      do: {:error, Error.auth("Key revoked upstream", reason: :key_revoked)}

    def import_key(_key, _opts), do: :unexpected

    @impl true
    def authorize_url(_opts), do: nil

    @impl true
    def start_device(_opts), do: {:ok, %{device_code: "", user_code: "CODE"}}

    @impl true
    def poll_device("granted", _opts),
      do: {:ok, %Credential{fields: %{access_token: "device-token"}, scopes: ["read"]}}

    def poll_device(_device_code, _opts), do: {:pending, :unknown}

    @impl true
    def refresh("refresh-token", opts) do
      send(Keyword.fetch!(opts, :test_pid), :refreshed)
      {:ok, %Credential{fields: %{access_token: "renewed"}, scopes: ["read"], subject: %{id: 1}}}
    end
  end

  test "the browser transaction binds the exact OAuth client and callback" do
    opts = [client_id: "provider-client", redirect_uri: "https://app.example/oauth/provider"]
    assert {:ok, _url, flow} = AccountSetup.start_browser(Provider, "tenant/user", "reader", opts)
    refute inspect(flow) =~ flow.verifier

    consume = fn "tenant/user", state when state == flow.state -> {:ok, flow} end
    opts = Keyword.put(opts, :test_pid, self())

    for mismatch <- [client_id: "other-client", redirect_uri: "https://app.example/oauth/other"] do
      assert {:error, %Error.AuthError{reason: :invalid_oauth_state}} =
               AccountSetup.finish_browser(
                 Provider,
                 "tenant/user",
                 flow.state,
                 "callback-code",
                 consume,
                 Keyword.merge(opts, [mismatch])
               )
    end

    refute_received :exchanged
  end

  test "device polling respects the provider interval and slow down response" do
    opts = [client_id: "provider-client", test_pid: self()]
    assert {:ok, flow} = AccountSetup.start_device(Provider, opts)
    refute inspect(flow) =~ "secret-device-code"

    assert {:pending, delay, ^flow} = AccountSetup.poll_device(flow, opts)
    assert delay in 1..5_000
    refute_received :polled

    due = %{flow | next_poll_at: System.monotonic_time(:millisecond)}
    assert {:pending, 10_000, %{interval_ms: 10_000}} = AccountSetup.poll_device(due, opts)
    assert_received :polled
  end

  test "imported keys return the provider credential and hide its fields" do
    assert {:ok, %Credential{fields: %{api_key: "valid-key"}, scopes: ["read"]} = credential} =
             AccountSetup.import_key(KeyProvider, "valid-key")

    refute inspect(credential) =~ "valid-key"

    assert {:error, %Error.AuthError{message: "Provider setup denied", reason: :key_revoked}} =
             AccountSetup.import_key(KeyProvider, "revoked-key", [])

    assert {:error, %Error.AuthError{reason: :provider_setup_failed}} =
             AccountSetup.import_key(KeyProvider, "other-key")
  end

  test "refresh returns the replacement credential" do
    assert {:ok, %Credential{fields: %{access_token: "renewed"}, subject: %{id: 1}}} =
             AccountSetup.refresh(KeyProvider, "refresh-token", test_pid: self())

    assert_received :refreshed
  end

  test "device setup returns the config error for a missing client id" do
    for opts <- [[client_id: ""], []] do
      assert {:error, %Error.ConfigError{key: :client_id}} =
               AccountSetup.start_device(Provider, opts)
    end
  end

  test "browser setup requires client options and a provider URL" do
    assert {:error, %Error.ConfigError{key: :redirect_uri}} =
             AccountSetup.start_browser(Provider, "tenant/user", "reader", client_id: "client")

    assert {:error, %Error.AuthError{reason: :provider_setup_failed}} =
             AccountSetup.start_browser(KeyProvider, "tenant/user", "reader",
               client_id: "client",
               redirect_uri: "https://app.example/oauth"
             )
  end

  test "finishing a browser transaction exchanges the code once for the stored target" do
    opts = [client_id: "provider-client", redirect_uri: "https://app.example/oauth/provider"]

    assert {:ok, url, flow} =
             AccountSetup.start_browser(Provider, "tenant/user", "reader", opts)

    query = url |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert query["state"] == flow.state
    assert query["code_challenge"] != flow.verifier

    consume = fn "tenant/user", state when state == flow.state -> {:ok, flow} end
    opts = Keyword.put(opts, :test_pid, self())

    assert {:ok, "reader", %Credential{fields: %{access_token: "secret"}}} =
             AccountSetup.finish_browser(
               Provider,
               "tenant/user",
               flow.state,
               "callback-code",
               consume,
               opts
             )

    assert_received :exchanged

    expired = %{flow | expires_at: DateTime.add(DateTime.utc_now(), -1, :second)}

    assert {:error, %Error.AuthError{reason: :invalid_oauth_state}} =
             AccountSetup.finish_browser(
               Provider,
               "tenant/user",
               flow.state,
               "callback-code",
               fn _principal, _state -> {:ok, expired} end,
               opts
             )

    assert {:error, %Error.AuthError{reason: :invalid_oauth_state}} =
             AccountSetup.finish_browser(Provider, "tenant/user", flow.state, "", consume, opts)

    refute_received :exchanged
  end

  test "device setup rejects incomplete provider responses" do
    assert {:error, %Error.AuthError{reason: :provider_setup_failed}} =
             AccountSetup.start_device(KeyProvider, client_id: "client")
  end

  test "device polling checks the client, expiry, and provider result" do
    opts = [client_id: "provider-client", test_pid: self()]
    assert {:ok, flow} = AccountSetup.start_device(Provider, opts)
    now = System.monotonic_time(:millisecond)

    assert {:error, %Error.AuthError{reason: :provider_setup_failed}} =
             AccountSetup.poll_device(flow, client_id: "other-client")

    assert {:error, %Error.AuthError{reason: :oauth_expired}} =
             AccountSetup.poll_device(%{flow | expires_at: now - 1}, opts)

    granted = %{flow | provider: KeyProvider, device_code: "granted", next_poll_at: now}

    assert {:ok, %Credential{fields: %{access_token: "device-token"}}} =
             AccountSetup.poll_device(granted, opts)

    assert {:error, %Error.AuthError{reason: :provider_setup_failed}} =
             AccountSetup.poll_device(%{granted | device_code: "other"}, opts)
  end
end
