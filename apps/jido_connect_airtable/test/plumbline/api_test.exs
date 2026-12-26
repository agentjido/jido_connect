defmodule JidoConnectAirtable.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Airtable.Attachment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachment_id: :required,
            filename: :optional,
            metadata: :optional,
            mime_type: :optional,
            size: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Airtable.Attachment{
            attachment_id: binary(),
            filename: binary() | nil | nil,
            metadata: map(),
            mime_type: binary() | nil | nil,
            size: integer() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Airtable.Base do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct base_id: :required,
            description: :optional,
            metadata: :optional,
            name: :optional,
            permission_level: :optional
    @type t() :: %Jido.Connect.Airtable.Base{
            base_id: binary(),
            description: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            permission_level: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Airtable.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Airtable.Client.Response do
    @spec handle_create_record_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Airtable.Record.t()}
    @spec handle_create_records_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, [Jido.Connect.Airtable.Record.t()]}
    @spec handle_delete_record_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Airtable.Record.t()}
    @spec handle_delete_records_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, [Jido.Connect.Airtable.Record.t()]}
    @spec handle_get_base_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, Jido.Connect.Airtable.Base.t()}
    @spec handle_get_record_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Airtable.Record.t()}
    @spec handle_list_bases_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, [Jido.Connect.Airtable.Base.t()]}
    @spec handle_list_records_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok,
               %{:records => [Jido.Connect.Airtable.Record.t()], optional(:offset) => String.t()}}
    @spec handle_list_tables_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok,
               %{:tables => [Jido.Connect.Airtable.Table.t()], optional(:offset) => String.t()}}
    @spec handle_update_record_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.Airtable.Record.t()}
    @spec handle_update_records_response(term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
            | {:ok, [Jido.Connect.Airtable.Record.t()]}
  end

  public_api Jido.Connect.Airtable.Client.Transport do
    @function api_request: 1
    @function handle_error_response: 1
    @spec api_request(String.t(), keyword()) :: Req.Request.t()
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Airtable.Client do
    @function create_record: 2
    @function create_records: 2
    @function credential_token: 1
    @function delete_record: 2
    @function delete_records: 2
    @function get_base: 2
    @function get_record: 2
    @function list_bases: 2
    @function list_records: 2
    @function list_tables: 2
    @function resolve: 1
    @function update_record: 2
    @function update_records: 2
  end

  public_api Jido.Connect.Airtable.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct author: :optional,
            comment_id: :required,
            created_time: :optional,
            metadata: :optional,
            text: :optional
    @type t() :: %Jido.Connect.Airtable.Comment{
            author: map() | nil | nil,
            comment_id: binary(),
            created_time: binary() | nil | nil,
            metadata: map(),
            text: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Airtable.Field do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            field_id: :required,
            metadata: :optional,
            name: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Airtable.Field{
            description: binary() | nil | nil,
            field_id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Airtable.Normalizer do
    @spec attachment(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Attachment.t()}
    @spec base(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Base.t()}
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Comment.t()}
    @spec field(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Field.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Pagination.t()}
    @spec record(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Record.t()}
    @spec table(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.Table.t()}
    @spec view(map()) :: {:error, term()} | {:ok, Jido.Connect.Airtable.View.t()}
  end

  public_api Jido.Connect.Airtable.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional, offset: :optional
    @type t() :: %Jido.Connect.Airtable.Pagination{metadata: map(), offset: binary() | nil | nil}
  end

  public_api Jido.Connect.Airtable.Record do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_time: :optional, fields: :optional, metadata: :optional, record_id: :required
    @type t() :: %Jido.Connect.Airtable.Record{
            created_time: binary() | nil | nil,
            fields: map(),
            metadata: map(),
            record_id: binary()
          }
  end

  public_api Jido.Connect.Airtable.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Airtable.Table do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            metadata: :optional,
            name: :optional,
            primary_field_id: :optional,
            table_id: :required
    @type t() :: %Jido.Connect.Airtable.Table{
            description: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            primary_field_id: binary() | nil | nil,
            table_id: binary()
          }
  end

  public_api Jido.Connect.Airtable.View do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            metadata: :optional,
            name: :optional,
            type: :optional,
            view_id: :required
    @type t() :: %Jido.Connect.Airtable.View{
            description: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            type: binary() | nil | nil,
            view_id: binary()
          }
  end

  public_api Jido.Connect.Airtable do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
