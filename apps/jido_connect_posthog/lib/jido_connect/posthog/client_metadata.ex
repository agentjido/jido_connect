defmodule Jido.Connect.PostHog.ClientMetadata do
  @moduledoc """
  Builds PostHog OAuth client metadata.

  PostHog has no OAuth app registration UI. Clients identify themselves with
  either:

  - a **Client ID Metadata Document (CIMD)**: `client_id` is the public HTTPS
    URL serving the JSON from `build/2`. PostHog fetches it on authorization
    and caches it according to `Cache-Control`. Hosts serve it from their own
    router, for example:

        get "/integrations/posthog/oauth/client-metadata.json", PostHogMetadataController, :show

        def show(conn, _params) do
          metadata = Jido.Connect.PostHog.ClientMetadata.build(MyAppWeb.Endpoint.url())

          conn
          |> put_resp_header("cache-control", Jido.Connect.PostHog.ClientMetadata.cache_control())
          |> json(metadata)
        end

  - **Dynamic Client Registration (DCR)**: `registration_request/2` builds the
    RFC 7591 body for `Jido.Connect.PostHog.OAuth.register_client/2`.

  The `client_id` and redirect URI are derived from one base URL so they
  cannot drift apart.
  """

  alias Jido.Connect.Error
  alias Jido.Connect.PostHog.OAuth

  @metadata_path "/integrations/posthog/oauth/client-metadata.json"
  @callback_path "/integrations/posthog/oauth/callback"
  @identity_scopes ["openid", "profile", "email"]
  @loopback_hosts ["localhost", "127.0.0.1", "::1", "[::1]"]

  @type option ::
          {:client_name, String.t()}
          | {:logo_uri, String.t()}
          | {:client_uri, String.t()}
          | {:redirect_uris, [String.t()]}
          | {:scopes, [String.t()]}
          | {:optional_scopes, [String.t()]}

  @doc "Path where hosts serve the CIMD document."
  @spec metadata_path() :: String.t()
  def metadata_path, do: @metadata_path

  @doc "Default OAuth callback path."
  @spec callback_path() :: String.t()
  def callback_path, do: @callback_path

  @doc "Returns the CIMD `client_id` URL for a public base URL."
  @spec client_id(String.t()) :: String.t()
  def client_id(base_url), do: trim(base_url) <> @metadata_path

  @doc "Returns the default OAuth callback URL for a public base URL."
  @spec callback_url(String.t()) :: String.t()
  def callback_url(base_url), do: trim(base_url) <> @callback_path

  @doc "Recommended `cache-control` header for the served CIMD document."
  @spec cache_control() :: String.t()
  def cache_control, do: "public, max-age=3600"

  @doc """
  Builds the CIMD JSON document for a public HTTPS base URL.

  Raises `Jido.Connect.Error.ConfigError` when the base URL is not HTTPS, a
  redirect URI violates PostHog's rules, or a scope is not declared by the
  `:oauth2_user` auth profile.
  """
  @spec build(String.t(), [option()]) :: map()
  def build(base_url, opts \\ []) when is_binary(base_url) and is_list(opts) do
    validate_https!(base_url, "PostHog CIMD client_id base URL")
    profile = OAuth.auth_profile()

    %{
      "client_id" => client_id(base_url),
      "client_name" => Keyword.get(opts, :client_name, "Jido Connect"),
      "redirect_uris" => redirect_uris!(base_url, opts),
      "token_endpoint_auth_method" => "none",
      "grant_types" => ["authorization_code", "refresh_token"],
      "response_types" => ["code"],
      "com.posthog.scopes" => scopes!(opts, :scopes, profile.default_scopes),
      "com.posthog.optional_scopes" => scopes!(opts, :optional_scopes, profile.optional_scopes)
    }
    |> maybe_put("logo_uri", Keyword.get(opts, :logo_uri))
    |> maybe_put("client_uri", Keyword.get(opts, :client_uri))
  end

  @doc "Encodes metadata as pretty-printed JSON."
  @spec to_json(map()) :: String.t()
  def to_json(metadata) when is_map(metadata), do: Jason.encode!(metadata, pretty: true)

  @doc """
  Builds an RFC 7591 Dynamic Client Registration request body.

  Unlike `build/2`, the base URL may be a loopback URL because only redirect
  URIs are registered.
  """
  @spec registration_request(String.t(), [option()]) :: map()
  def registration_request(base_url, opts \\ []) when is_binary(base_url) and is_list(opts) do
    profile = OAuth.auth_profile()

    scopes =
      scopes!(opts, :scopes, profile.default_scopes) ++
        scopes!(opts, :optional_scopes, profile.optional_scopes)

    %{
      "client_name" => Keyword.get(opts, :client_name, "Jido Connect"),
      "redirect_uris" => redirect_uris!(base_url, opts),
      "token_endpoint_auth_method" => "client_secret_post",
      "grant_types" => ["authorization_code", "refresh_token"],
      "response_types" => ["code"],
      "scope" => scopes |> Enum.uniq() |> Enum.join(" ")
    }
    |> maybe_put("logo_uri", Keyword.get(opts, :logo_uri))
    |> maybe_put("client_uri", Keyword.get(opts, :client_uri))
  end

  defp redirect_uris!(base_url, opts) do
    [callback_url(base_url) | Keyword.get(opts, :redirect_uris, [])]
    |> Enum.uniq()
    |> Enum.map(fn uri ->
      validate_redirect_uri!(uri)
      uri
    end)
  end

  defp scopes!(opts, key, default) do
    scopes = Keyword.get(opts, key, default)
    allowed = OAuth.auth_profile().scopes ++ @identity_scopes

    case scopes -- allowed do
      [] ->
        scopes

      unknown ->
        raise Error.config(
                "Unsupported PostHog OAuth scopes: #{Enum.join(unknown, ", ")}",
                key: key
              )
    end
  end

  defp validate_https!(url, label) do
    case URI.parse(url) do
      %URI{scheme: "https", host: host} when is_binary(host) and host != "" ->
        :ok

      _other ->
        raise Error.config("#{label} must be an https:// URL, got: #{url}", key: :base_url)
    end
  end

  defp validate_redirect_uri!(uri) do
    case URI.parse(uri) do
      %URI{scheme: "https", host: host} when is_binary(host) and host != "" ->
        :ok

      %URI{scheme: "http", host: host} when host in @loopback_hosts ->
        :ok

      _other ->
        raise Error.config(
                "PostHog redirect URIs must use https:// (or http:// on loopback), got: #{uri}",
                key: :redirect_uris
              )
    end
  end

  defp trim(base_url), do: String.trim_trailing(base_url, "/")

  defp maybe_put(map, _key, nil), do: map
  defp maybe_put(map, key, value), do: Map.put(map, key, value)
end
