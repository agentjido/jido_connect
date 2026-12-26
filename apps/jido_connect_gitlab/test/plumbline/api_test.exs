defmodule JidoConnectGitlab.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.GitLab.AppManifest do
    @function build: 1
    @spec api_fields(map()) :: [{String.t(), String.t()}]
    @spec build(String.t(), keyword()) :: map()
    @spec default_app_name() :: String.t()
    @spec default_scopes() :: [String.t()]
    @spec oauth_callback_url(String.t()) :: String.t()
    @spec settings_url(String.t()) :: String.t()
    @spec webhook_url(String.t()) :: String.t()
  end

  public_api Jido.Connect.GitLab.OAuth do
    @function authorize_url: 1
    @function exchange_code: 1
    @function exchange_code: 2
    @function refresh_token: 1
    @function refresh_token: 2
    @function revoke_token: 1
    @function revoke_token: 2
  end

  public_api Jido.Connect.GitLab.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.GitLab do
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end

  public_api Mix.Tasks.Jido.Connect.Gitlab.App.Create do
  end

  public_api Mix.Tasks.Jido.Connect.Gitlab.App.Manifest do
  end

  public_api Mix.Tasks.Jido.Connect.Gitlab.Ngrok do
  end
end
