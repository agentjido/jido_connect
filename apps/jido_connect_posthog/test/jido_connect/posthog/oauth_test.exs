defmodule Jido.Connect.PostHog.OAuthTest do
  @moduledoc """
  Offline tests for PostHog OAuth 2.0 helpers.

  Req.Test uses Plug.Conn internally, so Plug must be available at test
  runtime. The package declares {:plug, "~> 1.20", only: :test} in mix.exs.
  """
  use ExUnit.Case, async: false

  alias Jido.Connect
  alias Jido.Connect.Error
  alias Jido.Connect.PostHog.OAuth

  @redirect_uri "https://demo.test/integrations/posthog/oauth/callback"
  @cimd_client_id "https://demo.test/integrations/posthog/oauth/client-metadata.json"

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_posthog, :posthog_oauth_req_options,
      plug: {Req.Test, __MODULE__}
    )

    previous_secret = System.get_env("POSTHOG_CLIENT_SECRET")
    System.delete_env("POSTHOG_CLIENT_SECRET")

    on_exit(fn ->
      Application.delete_env(:jido_connect_posthog, :posthog_oauth_req_options)

      if previous_secret,
        do: System.put_env("POSTHOG_CLIENT_SECRET", previous_secret),
        else: System.delete_env("POSTHOG_CLIENT_SECRET")
    end)
  end

  describe "pkce_pair/0" do
    test "returns an RFC 7636 verifier and its S256 challenge" do
      %{code_verifier: verifier, code_challenge: challenge, code_challenge_method: "S256"} =
        OAuth.pkce_pair()

      assert byte_size(verifier) in 43..128
      assert verifier =~ ~r/\A[A-Za-z0-9_-]+\z/

      assert challenge ==
               :sha256 |> :crypto.hash(verifier) |> Base.url_encode64(padding: false)

      refute OAuth.pkce_pair().code_verifier == verifier
    end
  end

  describe "authorize_url/1" do
    test "defaults DCR clients to the region-agnostic router with PKCE and default scopes" do
      {uri, query} = authorize_params(client_id: "dcr-client")

      assert uri.host == "oauth.posthog.com"
      assert uri.path == "/oauth/authorize/"
      assert query["response_type"] == "code"
      assert query["client_id"] == "dcr-client"
      assert query["redirect_uri"] == @redirect_uri
      assert query["state"] == "state"
      assert query["code_challenge"] == "challenge"
      assert query["code_challenge_method"] == "S256"

      assert query["scope"] ==
               "query:read person:read insight:read feature_flag:read project:read"
    end

    test "supports an explicit region, base URL, and scopes" do
      {eu, query} = authorize_params(region: :eu, scopes: ["insight:read", "query:read"])
      {self_hosted, _query} = authorize_params(base_url: "https://posthog.example.com/")

      assert eu.host == "eu.posthog.com"
      assert query["scope"] == "insight:read query:read"
      assert self_hosted.host == "posthog.example.com"
      assert self_hosted.path == "/oauth/authorize/"
    end

    test "sends CIMD clients to their explicit regional server" do
      {uri, query} = authorize_params(client_id: @cimd_client_id, region: :us)

      assert uri.host == "us.posthog.com"
      assert query["client_id"] == @cimd_client_id
    end

    test "requires an explicit region for CIMD clients" do
      assert_raise Error.ConfigError, ~r/CIMD clients must pass region/, fn ->
        authorize_params(client_id: @cimd_client_id)
      end
    end

    test "treats nil or empty region and base URL as absent for CIMD clients" do
      for opts <- [[region: nil], [base_url: ""], [region: "", base_url: nil]] do
        assert_raise Error.ConfigError, ~r/CIMD clients must pass region/, fn ->
          authorize_params([client_id: @cimd_client_id] ++ opts)
        end
      end
    end

    test "requires TLS for an explicit base URL, except on loopback" do
      assert_raise Error.ConfigError, ~r/base_url must be an https/, fn ->
        authorize_params(base_url: "http://posthog.example.com")
      end

      {uri, _query} = authorize_params(base_url: "http://localhost:8000")
      assert uri.host == "localhost"
    end

    test "requires a PKCE code challenge" do
      assert_raise Error.ConfigError, ~r/code_challenge is required/, fn ->
        OAuth.authorize_url(client_id: "client", redirect_uri: @redirect_uri, state: "state")
      end
    end

    test "rejects unknown regions" do
      assert_raise Error.ConfigError, ~r/region must be :us or :eu/, fn ->
        authorize_params(region: :ap)
      end
    end
  end

  describe "exchange_code/2" do
    test "sends a CIMD public-client request and parses PostHog region fields" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.method == "POST"
        assert conn.host == "eu.posthog.com"
        assert conn.request_path == "/oauth/token/"

        params = form_params(conn)

        assert params == %{
                 "grant_type" => "authorization_code",
                 "code" => "code",
                 "redirect_uri" => @redirect_uri,
                 "code_verifier" => "verifier",
                 "client_id" => @cimd_client_id
               }

        Req.Test.json(conn, %{
          "access_token" => "pha_access",
          "refresh_token" => "phr_refresh",
          "token_type" => "Bearer",
          "expires_in" => 36_000,
          "scope" => "query:read insight:read",
          "scoped_teams" => [2],
          "scoped_organizations" => ["org-uuid"],
          "posthog_region" => "eu",
          "posthog_base_url" => "https://eu.posthog.com"
        })
      end)

      assert {:ok, token} =
               OAuth.exchange_code("code",
                 client_id: @cimd_client_id,
                 redirect_uri: @redirect_uri,
                 code_verifier: "verifier",
                 region: :eu
               )

      assert token == %{
               access_token: "pha_access",
               refresh_token: "phr_refresh",
               token_type: "Bearer",
               expires_in: 36_000,
               scope: ["query:read", "insight:read"],
               region: "eu",
               base_url: "https://eu.posthog.com",
               scoped_teams: [2],
               scoped_organizations: ["org-uuid"]
             }
    end

    test "sends client_secret_post for DCR clients and falls back to the explicit region" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "us.posthog.com"
        params = form_params(conn)
        assert params["client_id"] == "dcr-client"
        assert params["client_secret"] == "dcr-secret"

        Req.Test.json(conn, %{"access_token" => "pha_access", "scope" => "query:read"})
      end)

      assert {:ok, token} =
               OAuth.exchange_code("code",
                 client_id: "dcr-client",
                 client_secret: "dcr-secret",
                 redirect_uri: @redirect_uri,
                 code_verifier: "verifier",
                 region: :us
               )

      assert token.region == "us"
      assert token.base_url == "https://us.posthog.com"
      assert token.scoped_teams == []
    end

    test "requires an explicit region for CIMD token exchanges" do
      assert_raise Error.ConfigError, ~r/CIMD clients must pass region/, fn ->
        OAuth.exchange_code("code",
          client_id: @cimd_client_id,
          redirect_uri: @redirect_uri,
          code_verifier: "verifier"
        )
      end
    end

    test "requires a PKCE code verifier" do
      assert_raise Error.ConfigError, ~r/code_verifier is required/, fn ->
        OAuth.exchange_code("code", client_id: "client", redirect_uri: @redirect_uri)
      end
    end

    test "refuses to send a secret for a CIMD client id" do
      assert_raise Error.ConfigError, ~r/must not send a client_secret/, fn ->
        OAuth.exchange_code("code",
          client_id: @cimd_client_id,
          client_secret: "secret",
          redirect_uri: @redirect_uri,
          code_verifier: "verifier"
        )
      end
    end

    test "returns OAuth error bodies as provider errors" do
      Req.Test.expect(__MODULE__, fn conn ->
        conn
        |> Plug.Conn.put_status(400)
        |> Req.Test.json(%{"error" => "invalid_grant", "error_description" => "bad code"})
      end)

      assert {:error,
              %Error.ProviderError{provider: :posthog, reason: "invalid_grant", status: 400}} =
               exchange()
    end

    test "returns OAuth error bodies sent with a 2xx status as provider errors" do
      Req.Test.expect(__MODULE__, &Req.Test.json(&1, %{"error" => "invalid_grant"}))

      assert {:error,
              %Error.ProviderError{provider: :posthog, reason: "invalid_grant", status: 200}} =
               exchange()
    end

    test "rejects an untrusted posthog_base_url without exposing the tokens" do
      for base_url <- ["https://evil.example.com", "http://us.posthog.com"] do
        Req.Test.expect(__MODULE__, fn conn ->
          Req.Test.json(conn, %{
            "access_token" => "pha_access",
            "refresh_token" => "phr_refresh",
            "posthog_base_url" => base_url
          })
        end)

        assert {:error, %Error.ProviderError{reason: :invalid_response} = error} = exchange()
        assert error.details == %{posthog_base_url: base_url}
        refute inspect(error) =~ "pha_access"
        refute inspect(error) =~ "phr_refresh"
      end
    end

    test "accepts a self-hosted posthog_base_url when base_url is explicit" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "posthog.example.com"

        Req.Test.json(conn, %{
          "access_token" => "pha_access",
          "posthog_base_url" => "https://posthog.example.com/"
        })
      end)

      assert {:ok, %{base_url: "https://posthog.example.com"}} =
               OAuth.exchange_code("code",
                 client_id: "dcr-client",
                 redirect_uri: @redirect_uri,
                 code_verifier: "verifier",
                 base_url: "https://posthog.example.com"
               )
    end

    test "reads the DCR client secret from POSTHOG_CLIENT_SECRET" do
      System.put_env("POSTHOG_CLIENT_SECRET", "env-secret")

      Req.Test.expect(__MODULE__, fn conn ->
        assert form_params(conn)["client_secret"] == "env-secret"
        Req.Test.json(conn, %{"access_token" => "pha_access"})
      end)

      assert {:ok, %{access_token: "pha_access", base_url: nil}} =
               OAuth.exchange_code("code",
                 client_id: "dcr-client",
                 redirect_uri: @redirect_uri,
                 code_verifier: "verifier"
               )
    end

    test "returns invalid success payloads as provider errors" do
      Req.Test.expect(__MODULE__, &Req.Test.json(&1, %{"token_type" => "Bearer"}))

      assert {:error, %Error.ProviderError{reason: :invalid_response}} = exchange()
    end

    test "returns transport failures as provider errors" do
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

      assert {:error, %Error.ProviderError{reason: :request_error}} = exchange()
    end
  end

  describe "refresh_token/2" do
    test "refreshes with the refresh_token grant" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert form_params(conn) == %{
                 "grant_type" => "refresh_token",
                 "refresh_token" => "phr_old",
                 "client_id" => "dcr-client",
                 "client_secret" => "dcr-secret"
               }

        Req.Test.json(conn, %{
          "access_token" => "pha_new",
          "refresh_token" => "phr_new",
          "posthog_region" => "us",
          "posthog_base_url" => "https://us.posthog.com"
        })
      end)

      assert {:ok, %{access_token: "pha_new", refresh_token: "phr_new", region: "us"}} =
               OAuth.refresh_token("phr_old",
                 client_id: "dcr-client",
                 client_secret: "dcr-secret"
               )
    end

    test "returns refresh failures as provider errors" do
      Req.Test.expect(__MODULE__, fn conn ->
        conn |> Plug.Conn.put_status(400) |> Req.Test.json(%{"error" => "invalid_grant"})
      end)

      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :timeout))

      opts = [client_id: @cimd_client_id, region: :eu]

      assert {:error, %Error.ProviderError{reason: "invalid_grant", status: 400}} =
               OAuth.refresh_token("phr_old", opts)

      assert {:error, %Error.ProviderError{reason: :request_error}} =
               OAuth.refresh_token("phr_old", opts)
    end

    test "requires an explicit region for CIMD refreshes" do
      assert_raise Error.ConfigError, ~r/CIMD clients must pass region/, fn ->
        OAuth.refresh_token("phr_old", client_id: @cimd_client_id, region: nil)
      end
    end
  end

  describe "revoke_token/2" do
    test "revokes a token" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.request_path == "/oauth/revoke/"
        assert form_params(conn) == %{"token" => "pha_access", "client_id" => @cimd_client_id}
        Plug.Conn.send_resp(conn, 200, "")
      end)

      assert :ok = OAuth.revoke_token("pha_access", client_id: @cimd_client_id, region: "eu")
    end

    test "returns revocation failures as provider errors" do
      Req.Test.expect(__MODULE__, fn conn ->
        conn |> Plug.Conn.put_status(401) |> Req.Test.json(%{"error" => "invalid_client"})
      end)

      assert {:error, %Error.ProviderError{status: 401, reason: :http_error}} =
               OAuth.revoke_token("pha_access", client_id: @cimd_client_id, region: :us)
    end

    test "sends client_secret_post for DCR clients through the router" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "oauth.posthog.com"

        assert form_params(conn) == %{
                 "token" => "pha_access",
                 "client_id" => "dcr-client",
                 "client_secret" => "dcr-secret"
               }

        Plug.Conn.send_resp(conn, 200, "")
      end)

      assert :ok =
               OAuth.revoke_token("pha_access",
                 client_id: "dcr-client",
                 client_secret: "dcr-secret"
               )
    end

    test "returns transport failures as provider errors" do
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

      assert {:error, %Error.ProviderError{reason: :request_error}} =
               OAuth.revoke_token("pha_access", client_id: @cimd_client_id, region: :us)
    end

    test "requires an explicit region for CIMD revocations" do
      assert_raise Error.ConfigError, ~r/CIMD clients must pass region/, fn ->
        OAuth.revoke_token("pha_access", client_id: @cimd_client_id)
      end
    end
  end

  describe "register_client/2" do
    test "posts an RFC 7591 registration to the router" do
      request = %{"client_name" => "Jido", "redirect_uris" => [@redirect_uri]}

      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "oauth.posthog.com"
        assert conn.request_path == "/oauth/register/"
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        assert Jason.decode!(body) == request

        conn
        |> Plug.Conn.put_status(201)
        |> Req.Test.json(%{"client_id" => "dcr-client", "client_secret" => "dcr-secret"})
      end)

      assert {:ok, %{client_id: "dcr-client", client_secret: "dcr-secret", raw: %{}}} =
               OAuth.register_client(request)
    end

    test "returns registration failures as provider errors" do
      Req.Test.expect(__MODULE__, fn conn ->
        conn
        |> Plug.Conn.put_status(400)
        |> Req.Test.json(%{
          "error" => "invalid_redirect_uri",
          "error_description" => "must be https"
        })
      end)

      assert {:error, %Error.ProviderError{reason: "invalid_redirect_uri", status: 400}} =
               OAuth.register_client(%{}, region: :eu)
    end

    test "returns a 2xx response without a client_id as an invalid response" do
      Req.Test.expect(__MODULE__, &Req.Test.json(&1, %{"client_name" => "Jido"}))

      assert {:error, %Error.ProviderError{reason: :invalid_response}} =
               OAuth.register_client(%{})
    end

    test "returns non-JSON failures and transport errors as provider errors" do
      Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 502, "Bad Gateway"))
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

      assert {:error, %Error.ProviderError{reason: :http_error, status: 502}} =
               OAuth.register_client(%{})

      assert {:error, %Error.ProviderError{reason: :request_error}} =
               OAuth.register_client(%{})
    end
  end

  describe "credential_lease/3" do
    test "shapes a lease without the refresh token" do
      token = %{
        access_token: "pha_access",
        refresh_token: "phr_refresh",
        expires_in: 600,
        scope: ["query:read"],
        region: "eu",
        base_url: "https://eu.posthog.com",
        scoped_teams: [2],
        scoped_organizations: ["org-uuid"]
      }

      assert {:ok, %Connect.CredentialLease{} = lease} =
               OAuth.credential_lease(token, %{tenant_id: "tenant_1"}, owner_id: "user_1")

      assert lease.connection_id == "posthog-user-eu-user_1"
      assert lease.provider == :posthog
      assert lease.profile == :oauth2_user
      assert lease.owner_type == :app_user
      assert lease.scopes == ["query:read"]
      assert lease.fields.access_token == "pha_access"
      assert lease.fields.base_url == "https://eu.posthog.com"
      assert lease.fields.posthog_client == Jido.Connect.PostHog.Client
      refute Map.has_key?(lease.fields, :refresh_token)
      assert lease.metadata.region == "eu"
      assert lease.metadata.scoped_teams == [2]
      assert lease.fields.project_id == 2
      assert DateTime.diff(lease.expires_at, DateTime.utc_now()) in 590..600
    end

    test "requires an explicit project id unless exactly one project was granted" do
      token = %{access_token: "pha_access", scoped_teams: [2, 3]}

      assert {:error, %Error.ConfigError{key: :project_id}} =
               OAuth.credential_lease(token, %{}, owner_id: "user_1")

      assert {:error, %Error.ConfigError{key: :project_id}} =
               OAuth.credential_lease(%{access_token: "pha_access"}, %{}, owner_id: "user_1")

      assert {:error, %Error.ConfigError{key: :project_id}} =
               OAuth.credential_lease(token, %{}, owner_id: "user_1", project_id: "")

      assert {:ok, lease} =
               OAuth.credential_lease(token, %{}, owner_id: "user_1", project_id: 3)

      assert lease.fields.project_id == 3
    end

    test "honours explicit lease options" do
      expires_at = ~U[2030-01-01 00:00:00Z]

      assert {:ok, lease} =
               OAuth.credential_lease(%{access_token: "pha_access"}, %{},
                 owner_id: "user_1",
                 project_id: 1,
                 expires_at: expires_at,
                 profile: :oauth2_user,
                 owner_type: :user
               )

      assert lease.connection_id == "posthog-user-custom-user_1"
      assert lease.expires_at == expires_at
      assert lease.owner_type == :user
    end

    test "builds the lease from a stored connection" do
      connection =
        Connect.Connection.new!(%{
          id: "conn_1",
          provider: :posthog,
          profile: :oauth2_user,
          tenant_id: "tenant_1",
          owner_type: :app_user,
          owner_id: "user_1",
          status: :connected,
          scopes: ["query:read"]
        })

      token = %{access_token: "pha_access", region: "us", scope: ["query:read"]}

      assert {:ok, lease} =
               OAuth.credential_lease(token, %{}, connection: connection, project_id: 1)

      assert lease.connection_id == "conn_1"
      assert lease.owner_id == "user_1"
      assert lease.tenant_id == "tenant_1"
      assert lease.fields.access_token == "pha_access"
    end

    test "requires an owner, connection id, or connection" do
      assert_raise Error.ConfigError, ~r/require :owner_id/, fn ->
        OAuth.credential_lease(%{access_token: "pha_access", region: "us"}, %{}, project_id: 1)
      end
    end
  end

  defp authorize_params(opts) do
    url =
      [
        client_id: "client",
        redirect_uri: @redirect_uri,
        state: "state",
        code_challenge: "challenge"
      ]
      |> Keyword.merge(opts)
      |> OAuth.authorize_url()

    uri = URI.parse(url)
    {uri, URI.decode_query(uri.query)}
  end

  defp exchange do
    OAuth.exchange_code("code",
      client_id: @cimd_client_id,
      redirect_uri: @redirect_uri,
      code_verifier: "verifier",
      region: :us
    )
  end

  defp form_params(conn) do
    {:ok, body, _conn} = Plug.Conn.read_body(conn)
    URI.decode_query(body)
  end
end
