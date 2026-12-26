defmodule JidoConnectConfluence.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Confluence.ADF do
    @spec from_markdown(String.t()) :: :error | {:ok, map()}
    @spec to_text(map()) :: :error | {:ok, String.t()}
  end

  public_api Jido.Connect.Confluence.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Confluence.Client.Normalizer do
    @function page_metadata: 1
    @spec delete_effect(String.t()) :: :error | {:ok, map()}
    @spec page(map(), String.t(), pos_integer(), map()) ::
            :error | {:error, %{field: String.t(), adf_reason: atom()}} | {:ok, map()}
    @spec page_effect(map(), String.t(), String.t() | nil, nil | pos_integer(), String.t()) ::
            :error | {:ok, map()}
    @spec page_list(map(), map(), map()) :: :error | {:ok, map()}
    @spec page_metadata(map(), String.t() | nil) :: :error | {:ok, map()}
    @spec space(map(), String.t(), map()) :: :error | {:error, :not_found} | {:ok, map()}
    @spec space_ref(map(), String.t()) :: :error | {:error, :not_found} | {:ok, map()}
  end

  public_api Jido.Connect.Confluence.Client.Pages do
    @spec create(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec delete(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec get(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Confluence.Client.Request do
    @spec account(t()) :: String.t()
    @spec credential(t(), atom()) :: term()
    @spec from_runtime(map()) :: {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec new(Jido.Connect.Connection.t(), map()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec url(t(), String.t()) :: String.t()
    @struct connection: :required, credentials: :required, endpoint: :required
    @type t() :: %Jido.Connect.Confluence.Client.Request{
            connection: Jido.Connect.Connection.t(),
            credentials: map(),
            endpoint: String.t()
          }
  end

  public_api Jido.Connect.Confluence.Client.Spaces do
    @spec get(map(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec resolve(String.t(), Jido.Connect.Confluence.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Confluence.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @function request: 1
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(Jido.Connect.Confluence.Client.Request.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Confluence.Client do
    @function create_page: 2
    @function delete_page: 2
    @function get_page: 2
    @function get_space: 2
    @function list_pages: 2
    @function request_context: 1
    @function update_page: 2
    @spec resolve(map()) :: module()
  end

  public_api Jido.Connect.Confluence do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
