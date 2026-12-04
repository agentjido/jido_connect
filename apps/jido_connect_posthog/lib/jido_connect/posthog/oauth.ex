defmodule Jido.Connect.PostHog.OAuth do
  @moduledoc """
  PostHog OAuth 2.0 helpers.

  Hosts own callback state, the PKCE code verifier, durable connection storage,
  and credential storage (including the rotating refresh token). This module
  only builds URLs, exchanges, refreshes, and revokes tokens, registers
  clients, and shapes credential leases.

  ## Client modes

  - **Client ID Metadata Document (CIMD)**: `client_id` is the HTTPS URL of a
    JSON document built by `Jido.Connect.PostHog.ClientMetadata`. No client
    secret is used (`token_endpoint_auth_method: "none"`).
  - **Dynamic Client Registration (DCR)**: `client_id` and `client_secret`
    come from `register_client/2` and are sent as `client_secret_post`.

  PKCE (`S256`) is mandatory in both modes. Use `pkce_pair/0`.

  ## Regions

  CIMD clients must pass `region: :us | :eu` (or `base_url:` for
  self-hosted PostHog) to every call, and the request goes straight to that
  regional authorization server. The `https://oauth.posthog.com` router
  remembers a region per `client_id` for CIMD clients, so concurrent US and EU
  users of one client could race; the explicit region avoids that.

  DCR clients registered through the router default to
  `https://oauth.posthog.com`, which picks the user's region and routes each
  authorization code safely. They may also pass `:region` or `:base_url`.

  Token responses carry `region` and `base_url` so leases call the right API
  host. Pass the stored `region` back to `refresh_token/2` and
  `revoke_token/2`.
  """

  alias Jido.Connect
  alias Jido.Connect.{Data, Error, Scope}
  alias Jido.Connect.OAuth, as: CoreOAuth
  alias Jido.Connect.PostHog.Client

  @router_url "https://oauth.posthog.com"
  @region_urls %{us: "https://us.posthog.com", eu: "https://eu.posthog.com"}
  @loopback_hosts ["localhost", "127.0.0.1", "::1", "[::1]"]

  @doc "Returns the `:oauth2_user` auth profile declared by `Jido.Connect.PostHog`."
  @spec auth_profile() :: Connect.AuthProfile.t()
  def auth_profile do
    Enum.find(Jido.Connect.PostHog.integration().auth_profiles, &(&1.id == :oauth2_user))
  end

  @doc """
  Generates a PKCE pair.

  Store `code_verifier` with the OAuth `state` and pass `code_challenge` to
  `authorize_url/1`.
  """
  @spec pkce_pair() :: %{
          code_verifier: String.t(),
          code_challenge: String.t(),
          code_challenge_method: String.t()
        }
  def pkce_pair do
    verifier = :crypto.strong_rand_bytes(32) |> Base.url_encode64(padding: false)

    %{
      code_verifier: verifier,
      code_challenge: code_challenge(verifier),
      code_challenge_method: "S256"
    }
  end

  @doc "Builds the PostHog authorization URL for the PKCE code flow."
  def authorize_url(opts) when is_list(opts) do
    client_id = CoreOAuth.fetch_required!(opts, :client_id, "POSTHOG_CLIENT_ID")
    redirect_uri = Keyword.fetch!(opts, :redirect_uri)
    state = Keyword.fetch!(opts, :state)
    code_challenge = fetch_pkce!(opts, :code_challenge)

    scope =
      opts
      |> Keyword.get(:scopes, Keyword.get(opts, :scope, auth_profile().default_scopes))
      |> Scope.encode(separator: " ")

    CoreOAuth.authorize_url(client_server_url!(opts, client_id) <> "/oauth/authorize/", %{
      response_type: "code",
      client_id: client_id,
      redirect_uri: redirect_uri,
      scope: scope,
      state: state,
      code_challenge: code_challenge,
      code_challenge_method: "S256"
    })
  end

  @doc "Exchanges an authorization code and PKCE verifier for tokens."
  def exchange_code(code, opts \\ []) when is_binary(code) and is_list(opts) do
    redirect_uri = Keyword.fetch!(opts, :redirect_uri)
    code_verifier = fetch_pkce!(opts, :code_verifier)

    opts
    |> token_request(%{
      grant_type: "authorization_code",
      code: code,
      redirect_uri: redirect_uri,
      code_verifier: code_verifier
    })
    |> handle_token_response(opts)
  end

  @doc """
  Refreshes an access token.

  PostHog rotates refresh tokens: persist the returned `refresh_token`. Scopes
  never widen on refresh; request new scopes with a fresh authorization.
  """
  def refresh_token(refresh_token, opts \\ [])
      when is_binary(refresh_token) and is_list(opts) do
    opts
    |> token_request(%{grant_type: "refresh_token", refresh_token: refresh_token})
    |> handle_token_response(opts)
  end

  @doc "Revokes a PostHog access or refresh token."
  def revoke_token(token, opts \\ []) when is_binary(token) and is_list(opts) do
    auth = client_auth(opts)

    opts
    |> client_server_url!(auth.client_id)
    |> oauth_req("/oauth/revoke/")
    |> Req.post(form: Map.merge(%{token: token}, auth))
    |> case do
      {:ok, %{status: status}} when status in 200..299 ->
        :ok

      {:ok, %{status: status, body: body}} ->
        {:error,
         Error.provider("PostHog OAuth token revocation failed",
           provider: :posthog,
           reason: :http_error,
           status: status,
           details: %{message: error_message(body), body: body}
         )}

      {:error, reason} ->
        {:error,
         Error.provider("PostHog OAuth token revocation failed",
           provider: :posthog,
           reason: :request_error,
           details: %{reason: reason}
         )}
    end
  end

  @doc """
  Registers an OAuth client with RFC 7591 Dynamic Client Registration.

  `request` is usually built by
  `Jido.Connect.PostHog.ClientMetadata.registration_request/2`. Through the
  default `https://oauth.posthog.com` router, the client is registered in both
  PostHog Cloud regions.
  """
  def register_client(request, opts \\ []) when is_map(request) and is_list(opts) do
    opts
    |> server_url()
    |> oauth_req("/oauth/register/")
    |> Req.post(json: request)
    |> case do
      {:ok, %{status: status, body: body}} when status in 200..299 ->
        case Data.get(body, "client_id") do
          client_id when is_binary(client_id) ->
            {:ok,
             %{
               client_id: client_id,
               client_secret: Data.get(body, "client_secret"),
               raw: body
             }}

          _other ->
            invalid_success_response(
              "PostHog OAuth client registration response was invalid",
              body
            )
        end

      {:ok, %{status: status, body: body}} ->
        {:error,
         Error.provider("PostHog OAuth client registration failed",
           provider: :posthog,
           reason: error_reason(body),
           status: status,
           details: %{message: error_message(body), body: body}
         )}

      {:error, reason} ->
        {:error,
         Error.provider("PostHog OAuth client registration failed",
           provider: :posthog,
           reason: :request_error,
           details: %{reason: reason}
         )}
    end
  end

  @doc """
  Shapes a `Jido.Connect.CredentialLease` from a token map.

  The lease `project_id` is `opts[:project_id]`, or the single project when the
  user granted access to exactly one (`scoped_teams`). When neither identifies
  a project, it returns `{:error, %Jido.Connect.Error.ConfigError{key:
  :project_id}}`: PostHog's `@current` alias follows the project the user last
  opened, so actions never fall back to it. The refresh token is never placed
  in the lease; hosts store it separately.
  """
  def credential_lease(token, context, opts \\ []) when is_map(token) do
    case Keyword.get(opts, :project_id) || sole_team(token) do
      project_id when project_id in [nil, ""] ->
        {:error,
         Error.config(
           "PostHog OAuth leases require :project_id unless the grant covers exactly one project",
           key: :project_id,
           details: %{scoped_teams: Map.get(token, :scoped_teams, [])}
         )}

      project_id ->
        build_credential_lease(token, context, project_id, opts)
    end
  end

  defp build_credential_lease(token, context, project_id, opts) do
    region = Map.get(token, :region)
    owner_id = Keyword.get(opts, :owner_id)
    connection = Keyword.get(opts, :connection)

    connection_id =
      Keyword.get(opts, :connection_id) || default_connection_id(connection, region, owner_id)

    expires_at =
      Keyword.get_lazy(opts, :expires_at, fn ->
        DateTime.add(DateTime.utc_now(), Map.get(token, :expires_in) || 3600, :second)
      end)

    scopes = Map.get(token, :scope, [])

    fields = %{
      access_token: Map.fetch!(token, :access_token),
      base_url: Map.get(token, :base_url),
      project_id: project_id,
      posthog_client: Keyword.get(opts, :posthog_client, Client)
    }

    metadata = %{
      context: context,
      region: region,
      scoped_teams: Map.get(token, :scoped_teams, []),
      scoped_organizations: Map.get(token, :scoped_organizations, []),
      scopes: scopes
    }

    lease_opts = [
      connection_id: connection_id,
      expires_at: expires_at,
      scopes: scopes,
      metadata: metadata
    ]

    case connection do
      %Connect.Connection{} = connection ->
        Connect.CredentialLease.from_connection(connection, fields, lease_opts)

      _other ->
        Connect.CredentialLease.new(%{
          connection_id: connection_id,
          provider: :posthog,
          profile: Keyword.get(opts, :profile, :oauth2_user),
          tenant_id: Data.get(context, :tenant_id),
          owner_type: Keyword.get(opts, :owner_type, :app_user),
          owner_id: owner_id,
          scopes: scopes,
          expires_at: expires_at,
          fields: fields,
          metadata: metadata
        })
    end
  end

  defp default_connection_id(%Connect.Connection{id: id}, _region, _owner_id), do: id

  defp default_connection_id(_connection, _region, owner_id) when owner_id in [nil, ""] do
    raise Error.config(
            "PostHog credential leases require :owner_id, :connection_id, or :connection",
            key: :owner_id
          )
  end

  defp default_connection_id(_connection, region, owner_id),
    do: "posthog-user-#{region || "custom"}-#{owner_id}"

  # A token limited to exactly one project identifies it; any other grant
  # needs an explicit project id.
  defp sole_team(token) do
    case Map.get(token, :scoped_teams, []) do
      [team_id] -> team_id
      _other -> nil
    end
  end

  @doc false
  def code_challenge(verifier) when is_binary(verifier) do
    :sha256 |> :crypto.hash(verifier) |> Base.url_encode64(padding: false)
  end

  @doc false
  @spec server_url(keyword()) :: String.t()
  def server_url(opts) when is_list(opts) do
    cond do
      base_url = present(opts, :base_url) ->
        base_url |> String.trim_trailing("/") |> validate_server_url!()

      region = present(opts, :region) ->
        region_url(region)

      true ->
        @router_url
    end
  end

  # Tokens, client secrets, and PKCE verifiers are sent to this server, so it
  # must use TLS (plain http is only allowed on loopback for local testing).
  defp validate_server_url!(url) do
    if secure_url?(url) do
      url
    else
      raise Error.config(
              "PostHog base_url must be an https:// URL (or http:// on loopback), got: #{url}",
              key: :base_url
            )
    end
  end

  defp secure_url?(url) do
    case URI.parse(url) do
      %URI{scheme: "https", host: host} when is_binary(host) and host != "" -> true
      %URI{scheme: "http", host: host} when host in @loopback_hosts -> true
      _other -> false
    end
  end

  defp present(opts, key) do
    case Keyword.get(opts, key) do
      value when value in [nil, ""] -> nil
      value -> value
    end
  end

  defp region_url(region) do
    Map.get(@region_urls, region_key(region)) ||
      raise Error.config("PostHog region must be :us or :eu, got: #{inspect(region)}",
              key: :region
            )
  end

  defp region_key(region) when region in [:us, "us", "US"], do: :us
  defp region_key(region) when region in [:eu, "eu", "EU"], do: :eu
  defp region_key(_region), do: nil

  defp token_request(opts, params) do
    auth = client_auth(opts)

    opts
    |> client_server_url!(auth.client_id)
    |> oauth_req("/oauth/token/")
    |> Req.post(form: Map.merge(params, auth))
  end

  # The oauth.posthog.com router routes token exchanges for CIMD clients by a
  # region it remembers per client_id, so concurrent US/EU users of the same
  # client can race. CIMD clients must talk to their regional server directly.
  defp client_server_url!(opts, client_id) do
    if cimd_client?(client_id) and not explicit_server?(opts) do
      raise Error.config(
              "PostHog CIMD clients must pass region: :us | :eu (or base_url:); " <>
                "the oauth.posthog.com router cannot route CIMD token exchanges per user",
              key: :region
            )
    end

    server_url(opts)
  end

  defp explicit_server?(opts),
    do: present(opts, :base_url) != nil or present(opts, :region) != nil

  defp cimd_client?(client_id), do: String.starts_with?(client_id, "https://")

  defp oauth_req(server_url, path) do
    CoreOAuth.req(
      base_url: server_url <> path,
      headers: [{"accept", "application/json"}]
    )
    |> Req.merge(Application.get_env(:jido_connect_posthog, :posthog_oauth_req_options, []))
  end

  defp client_auth(opts) do
    client_id = CoreOAuth.fetch_required!(opts, :client_id, "POSTHOG_CLIENT_ID")
    client_secret = Keyword.get(opts, :client_secret) || System.get_env("POSTHOG_CLIENT_SECRET")

    cond do
      client_secret in [nil, ""] ->
        %{client_id: client_id}

      cimd_client?(client_id) ->
        raise Error.config(
                "PostHog CIMD client_id URLs must not send a client_secret; unset POSTHOG_CLIENT_SECRET",
                key: "POSTHOG_CLIENT_SECRET"
              )

      true ->
        %{client_id: client_id, client_secret: client_secret}
    end
  end

  defp fetch_pkce!(opts, key) do
    case Keyword.get(opts, key) do
      value when is_binary(value) and value != "" ->
        value

      _other ->
        raise Error.config("#{key} is required; PostHog requires PKCE (use pkce_pair/0)",
                key: key
              )
    end
  end

  defp handle_token_response({:ok, %{status: status, body: body}}, opts)
       when status in 200..299 do
    cond do
      error = Data.get(body, "error") ->
        {:error,
         Error.provider("PostHog OAuth token request failed",
           provider: :posthog,
           reason: error,
           status: status,
           details: %{description: Data.get(body, "error_description"), body: body}
         )}

      access_token = Data.get(body, "access_token") ->
        token_result(access_token, body, opts)

      true ->
        invalid_success_response("PostHog OAuth token response was invalid", body)
    end
  end

  defp handle_token_response({:ok, %{status: status, body: body}}, _opts) do
    {:error,
     Error.provider("PostHog OAuth token request failed",
       provider: :posthog,
       reason: error_reason(body),
       status: status,
       details: %{message: error_message(body), body: body}
     )}
  end

  defp handle_token_response({:error, reason}, _opts) do
    {:error,
     Error.provider("PostHog OAuth token request failed",
       provider: :posthog,
       reason: :request_error,
       details: %{reason: reason}
     )}
  end

  defp token_result(access_token, body, opts) do
    case api_base_url(Data.get(body, "posthog_base_url"), opts) do
      {:ok, base_url} ->
        {:ok,
         %{
           access_token: access_token,
           refresh_token: Data.get(body, "refresh_token"),
           token_type: Data.get(body, "token_type"),
           expires_in: Data.get(body, "expires_in"),
           scope: body |> Data.get("scope") |> Scope.parse(),
           region: Data.get(body, "posthog_region") || region_name(opts),
           base_url: base_url,
           scoped_teams: Data.get(body, "scoped_teams") || [],
           scoped_organizations: Data.get(body, "scoped_organizations") || []
         }}

      {:error, url} ->
        # The body carries live tokens, so only the rejected URL is reported.
        {:error,
         Error.provider("PostHog OAuth token response had an untrusted posthog_base_url",
           provider: :posthog,
           reason: :invalid_response,
           details: %{posthog_base_url: url}
         )}
    end
  end

  # Leases send the bearer token to this API host on every action. PostHog
  # Cloud flows only accept *.posthog.com hosts; self-hosted flows (explicit
  # base_url) accept any TLS host.
  defp api_base_url(nil, opts), do: {:ok, fallback_api_base(opts)}

  defp api_base_url(url, opts) when is_binary(url) do
    trimmed = String.trim_trailing(url, "/")

    if secure_url?(trimmed) and (present(opts, :base_url) != nil or posthog_cloud?(trimmed)) do
      {:ok, trimmed}
    else
      {:error, url}
    end
  end

  defp api_base_url(url, _opts), do: {:error, url}

  defp posthog_cloud?(url) do
    case URI.parse(url) do
      %URI{scheme: "https", host: host} when is_binary(host) ->
        host = String.downcase(host)
        host == "posthog.com" or String.ends_with?(host, ".posthog.com")

      _other ->
        false
    end
  end

  defp region_name(opts) do
    case present(opts, :region) do
      nil -> nil
      region -> to_string(region)
    end
  end

  defp fallback_api_base(opts) do
    if explicit_server?(opts) do
      server_url(opts)
    end
  end

  defp error_reason(body) when is_map(body), do: Data.get(body, "error", :http_error)
  defp error_reason(_body), do: :http_error

  defp error_message(body) when is_map(body) do
    Data.get(body, "error_description") || Data.get(body, "detail") ||
      Data.get(body, "error", body)
  end

  defp error_message(body), do: body

  defp invalid_success_response(message, body) do
    {:error,
     Error.provider(message,
       provider: :posthog,
       reason: :invalid_response,
       details: %{body: body}
     )}
  end
end
