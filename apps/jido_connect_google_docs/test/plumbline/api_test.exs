defmodule JidoConnectGoogleDocs.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Docs.BatchUpdateRequest do
    @spec max_requests() :: pos_integer()
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec supported_operations() :: MapSet.t(String.t())
    @spec validate_requests(term()) :: :ok | {:error, term()}
    @struct document_id: :required,
            metadata: :optional,
            requests: :required,
            write_control: :optional
    @type t() :: %Jido.Connect.Google.Docs.BatchUpdateRequest{
            document_id: binary(),
            metadata: map(),
            requests: [map()],
            write_control: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Docs.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Docs.Client.Documents do
    @spec batch_update(map(), String.t()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec create_document(map(), String.t()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Google.Docs.Document.t()}
    @spec get_document(map(), String.t()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Google.Docs.Document.t()}
  end

  public_api Jido.Connect.Google.Docs.Client.Response do
    @spec handle_batch_update_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec handle_document_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Google.Docs.Document.t()}
  end

  public_api Jido.Connect.Google.Docs.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec docs_base_url() :: String.t()
    @spec docs_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Docs.Client do
    @function batch_update: 2
    @function create_document: 2
    @function get_document: 2
  end

  public_api Jido.Connect.Google.Docs.Document do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct body: :optional,
            document_id: :required,
            document_style: :optional,
            metadata: :optional,
            named_styles: :optional,
            revision_id: :optional,
            suggestions_view_mode: :optional,
            tabs: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Google.Docs.Document{
            body: map() | nil | nil,
            document_id: binary(),
            document_style: map() | nil | nil,
            metadata: map(),
            named_styles: map() | nil | nil,
            revision_id: binary() | nil | nil,
            suggestions_view_mode: binary() | nil | nil,
            tabs: [
              %Jido.Connect.Google.Docs.Tab{
                body: map() | nil | nil,
                child_tabs: [term()],
                metadata: map(),
                tab_id: binary() | nil | nil,
                title: binary() | nil | nil
              }
            ],
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Docs.DocumentRequest do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct body: :optional, metadata: :optional, revision_id: :optional, title: :optional
    @type t() :: %Jido.Connect.Google.Docs.DocumentRequest{
            body: map() | nil | nil,
            metadata: map(),
            revision_id: binary() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Docs.DocumentResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct document_id: :optional, metadata: :optional, revision_id: :optional, title: :optional
    @type t() :: %Jido.Connect.Google.Docs.DocumentResult{
            document_id: binary() | nil | nil,
            metadata: map(),
            revision_id: binary() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Docs.Normalizer do
    @spec batch_update_result(map()) :: {:error, term()} | {:ok, map()}
    @spec document(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Docs.Document.t()}
    @spec document_request(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Docs.DocumentRequest.t()}
    @spec document_result(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Docs.DocumentResult.t()}
    @spec tab(term()) :: {:error, term()} | {:ok, Jido.Connect.Google.Docs.Tab.t()}
  end

  public_api Jido.Connect.Google.Docs.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Docs.Tab do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct body: :optional,
            child_tabs: :optional,
            metadata: :optional,
            tab_id: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Google.Docs.Tab{
            body: map() | nil | nil,
            child_tabs: [term()],
            metadata: map(),
            tab_id: binary() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Docs do
    @function editor_pack: 0
    @function readonly_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
