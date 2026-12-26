defmodule JidoConnectMicrosoftSharepoint.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.MicrosoftSharepoint.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec metadata() :: Jido.Connect.Catalog.Pack.t()
    @spec read() :: Jido.Connect.Catalog.Pack.t()
    @spec sync() :: Jido.Connect.Catalog.Pack.t()
    @spec write() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.MicrosoftSharepoint.Column do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct column_id: :required,
            column_type: :optional,
            description: :optional,
            display_name: :optional,
            enforce_unique_values: :optional,
            hidden: :optional,
            indexed: :optional,
            metadata: :optional,
            name: :optional,
            read_only: :optional,
            required: :optional,
            settings: :optional
    @type t() :: %Jido.Connect.MicrosoftSharepoint.Column{
            column_id: binary(),
            column_type: binary() | nil | nil,
            description: binary() | nil | nil,
            display_name: binary() | nil | nil,
            enforce_unique_values: boolean() | nil | nil,
            hidden: boolean() | nil | nil,
            indexed: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            read_only: boolean() | nil | nil,
            required: boolean() | nil | nil,
            settings: map()
          }
  end

  public_api Jido.Connect.MicrosoftSharepoint.ListItem do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct content_type: :optional,
            created_by: :optional,
            created_date_time: :optional,
            deleted: :optional,
            etag: :optional,
            fields: :optional,
            item_id: :required,
            last_modified_by: :optional,
            last_modified_date_time: :optional,
            metadata: :optional,
            name: :optional,
            sharepoint_ids: :optional,
            web_url: :optional
    @type t() :: %Jido.Connect.MicrosoftSharepoint.ListItem{
            content_type: map() | nil | nil,
            created_by: map() | nil | nil,
            created_date_time: binary() | nil | nil,
            deleted: boolean(),
            etag: binary() | nil | nil,
            fields: map(),
            item_id: binary(),
            last_modified_by: map() | nil | nil,
            last_modified_date_time: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            sharepoint_ids: map() | nil | nil,
            web_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftSharepoint.Normalizer do
    @spec column(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftSharepoint.Column.t()}
    @spec list_item(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftSharepoint.ListItem.t()}
    @spec normalize_list([map()], (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, [struct()]}
    @spec page(map(), (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, %{items: [struct()], next_link: String.t() | nil}}
    @spec site(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftSharepoint.Site.t()}
    @spec site_list(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftSharepoint.SiteList.t()}
  end

  public_api Jido.Connect.MicrosoftSharepoint.Privacy do
    @function personal_data_fields: 0
    @function raw_content_key?: 1
    @function workspace_content_fields: 0
  end

  public_api Jido.Connect.MicrosoftSharepoint.ScopeResolver do
    @spec required_scopes(map(), map(), map()) :: [String.t()]
  end

  public_api Jido.Connect.MicrosoftSharepoint.Site do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_date_time: :optional,
            description: :optional,
            display_name: :optional,
            is_personal_site: :optional,
            last_modified_date_time: :optional,
            metadata: :optional,
            name: :optional,
            sharepoint_ids: :optional,
            site_collection: :optional,
            site_id: :required,
            web_url: :optional
    @type t() :: %Jido.Connect.MicrosoftSharepoint.Site{
            created_date_time: binary() | nil | nil,
            description: binary() | nil | nil,
            display_name: binary() | nil | nil,
            is_personal_site: boolean() | nil | nil,
            last_modified_date_time: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            sharepoint_ids: map() | nil | nil,
            site_collection: map() | nil | nil,
            site_id: binary(),
            web_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftSharepoint.SiteList do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_date_time: :optional,
            description: :optional,
            display_name: :optional,
            last_modified_date_time: :optional,
            list: :optional,
            list_id: :required,
            metadata: :optional,
            name: :optional,
            sharepoint_ids: :optional,
            system: :optional,
            web_url: :optional
    @type t() :: %Jido.Connect.MicrosoftSharepoint.SiteList{
            created_date_time: binary() | nil | nil,
            description: binary() | nil | nil,
            display_name: binary() | nil | nil,
            last_modified_date_time: binary() | nil | nil,
            list: map() | nil | nil,
            list_id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            sharepoint_ids: map() | nil | nil,
            system: map() | nil | nil,
            web_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftSharepoint do
    @function destructive_pack: 0
    @function metadata_pack: 0
    @function read_pack: 0
    @function sync_pack: 0
    @function write_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
