defmodule JidoConnectBitbucket.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Bitbucket.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Bitbucket.Client.Normalizer do
    @spec normalize_list(map(), map()) :: :error | {:ok, map()}
  end

  public_api Jido.Connect.Bitbucket.Client.PullRequests do
    @function list: 3
    @spec list(String.t(), String.t(), Jido.Connect.Bitbucket.Client.Request.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Bitbucket.Client.Request do
    @spec account(t()) :: String.t()
    @spec credential(t(), atom()) :: term()
    @spec from_runtime(map()) :: {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec new(Jido.Connect.Connection.t(), map()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec url(t(), String.t()) :: String.t()
    @struct connection: :required, credentials: :required, endpoint: :required
    @type t() :: %Jido.Connect.Bitbucket.Client.Request{
            connection: Jido.Connect.Connection.t(),
            credentials: map(),
            endpoint: String.t()
          }
  end

  public_api Jido.Connect.Bitbucket.Client.Transport do
    @function request: 1
    @spec handle_error_response(term()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(Jido.Connect.Bitbucket.Client.Request.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Bitbucket.Client do
    @function list_pull_requests: 3
    @function list_pull_requests: 4
    @function request_context: 1
    @spec resolve(map()) :: module()
  end

  public_api Jido.Connect.Bitbucket do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
