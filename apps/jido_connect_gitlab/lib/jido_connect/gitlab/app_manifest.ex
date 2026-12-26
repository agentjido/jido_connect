defmodule Jido.Connect.GitLab.AppManifest do
  @moduledoc """
  Builds GitLab OAuth application settings for a host that implements the
  callback and webhook routes. The bundled demo does not serve these routes.

  GitLab has no manifest-based app registration flow like GitHub or Slack.
  This module describes the OAuth application (name, redirect URI, scopes)
  so it can be pasted into the GitLab UI or posted to the
  `POST /api/v4/applications` admin endpoint.
  """

  @default_scopes ["read_api"]

  @doc "Builds settings for the host URL and the selected scopes."
  @spec build(String.t(), keyword()) :: map()
  def build(public_url, opts \\ []) when is_binary(public_url) and is_list(opts) do
    public_url = String.trim_trailing(public_url, "/")

    %{
      name: Keyword.get_lazy(opts, :name, &default_app_name/0),
      redirect_uri: oauth_callback_url(public_url),
      scopes: Keyword.get(opts, :scopes, @default_scopes),
      confidential: Keyword.get(opts, :confidential, true),
      webhook_url: webhook_url(public_url)
    }
  end

  @doc "Form fields accepted by `POST /api/v4/applications`."
  @spec api_fields(map()) :: [{String.t(), String.t()}]
  def api_fields(manifest) do
    [
      {"name", manifest.name},
      {"redirect_uri", manifest.redirect_uri},
      {"scopes", Enum.join(manifest.scopes, " ")},
      {"confidential", to_string(manifest.confidential)}
    ]
  end

  @doc "Lists the read scopes requested by default."
  @spec default_scopes() :: [String.t()]
  def default_scopes, do: @default_scopes

  @doc "Generates a development application name with a random suffix."
  @spec default_app_name() :: String.t()
  def default_app_name do
    suffix = :crypto.strong_rand_bytes(3) |> Base.encode16(case: :lower)
    "Jido Connect Dev #{suffix}"
  end

  @doc "GitLab UI page for creating user-owned OAuth applications."
  @spec settings_url(String.t()) :: String.t()
  def settings_url(gitlab_url),
    do: String.trim_trailing(gitlab_url, "/") <> "/-/user_settings/applications"

  @doc "Returns the callback URL to register with GitLab."
  @spec oauth_callback_url(String.t()) :: String.t()
  def oauth_callback_url(public_url),
    do: String.trim_trailing(public_url, "/") <> "/integrations/gitlab/oauth/callback"

  @doc "Returns the host endpoint for GitLab webhook deliveries."
  @spec webhook_url(String.t()) :: String.t()
  def webhook_url(public_url),
    do: String.trim_trailing(public_url, "/") <> "/integrations/gitlab/webhook"
end
