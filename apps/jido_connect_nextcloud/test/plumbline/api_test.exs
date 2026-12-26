defmodule JidoConnectNextcloud.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Nextcloud.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec files_destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec files_readonly() :: Jido.Connect.Catalog.Pack.t()
    @spec files_write() :: Jido.Connect.Catalog.Pack.t()
    @spec full() :: Jido.Connect.Catalog.Pack.t()
    @spec office() :: Jido.Connect.Catalog.Pack.t()
    @spec sharing() :: Jido.Connect.Catalog.Pack.t()
    @spec sharing_destructive() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Nextcloud.Client.OCS do
    @function capabilities: 1
    @function create_share: 2
    @function delete_share: 2
    @function get_share: 2
    @function list_shares: 1
    @function list_shares: 2
    @function office_launch_token: 4
    @function search_sharees: 2
    @function update_share: 3
  end

  public_api Jido.Connect.Nextcloud.Client.Transport do
    @function handle_error_response: 1
    @function handle_error_response: 2
    @function invalid_success_response: 2
    @function request: 1
    @function request: 2
    @function request: 3
  end

  public_api Jido.Connect.Nextcloud.Client.WebDAV do
    @function copy: 3
    @function copy: 4
    @function delete: 2
    @function download: 2
    @function mkcol: 2
    @function move: 3
    @function move: 4
    @function propfind: 2
    @function propfind: 3
    @function search: 2
    @function search: 3
    @function upload: 3
    @function upload: 4
  end

  public_api Jido.Connect.Nextcloud.FileNode do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct content_type: :optional,
            etag: :optional,
            favorite?: :optional,
            file_id: :optional,
            has_preview?: :optional,
            last_modified: :optional,
            metadata: :optional,
            name: :optional,
            note: :optional,
            owner_display_name: :optional,
            owner_id: :optional,
            path: :required,
            permissions: :optional,
            share_permissions: :optional,
            share_types: :optional,
            size: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Nextcloud.FileNode{
            content_type: binary() | nil | nil,
            etag: binary() | nil | nil,
            favorite?: boolean(),
            file_id: binary() | nil | nil,
            has_preview?: boolean() | nil | nil,
            last_modified: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            note: binary() | nil | nil,
            owner_display_name: binary() | nil | nil,
            owner_id: binary() | nil | nil,
            path: binary(),
            permissions: binary() | nil | nil,
            share_permissions: integer() | nil | nil,
            share_types: [integer()],
            size: integer() | nil | nil,
            type: :file | :folder | :unknown
          }
  end

  public_api Jido.Connect.Nextcloud.LoginFlow do
    @function init: 1
    @function init: 2
    @function poll: 2
    @function poll: 3
  end

  public_api Jido.Connect.Nextcloud.Normalizer do
    @function dav_node: 1
    @function dav_node: 2
    @function dav_nodes: 1
    @function dav_nodes: 2
    @function ocs_data: 1
    @function office_capabilities: 1
    @function office_launch: 1
    @function public_map: 1
    @function share: 1
    @function sharee: 1
    @function sharees: 1
    @function shares: 1
  end

  public_api Jido.Connect.Nextcloud.OAuth do
    @function authorize_url: 1
    @function exchange_code: 1
    @function exchange_code: 2
    @function refresh_token: 1
    @function refresh_token: 2
  end

  public_api Jido.Connect.Nextcloud.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Nextcloud.Share do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            expiration: :optional,
            file_source: :optional,
            file_target: :optional,
            item_source: :optional,
            item_type: :optional,
            label: :optional,
            metadata: :optional,
            note: :optional,
            path: :optional,
            permissions: :optional,
            share_id: :required,
            share_type: :optional,
            share_with: :optional,
            share_with_display_name: :optional,
            token: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Nextcloud.Share{
            created_at: binary() | nil | nil,
            expiration: binary() | nil | nil,
            file_source: binary() | nil | nil,
            file_target: binary() | nil | nil,
            item_source: binary() | nil | nil,
            item_type: binary() | nil | nil,
            label: binary() | nil | nil,
            metadata: map(),
            note: binary() | nil | nil,
            path: binary() | nil | nil,
            permissions: integer() | nil | nil,
            share_id: binary(),
            share_type: integer() | nil | nil,
            share_with: binary() | nil | nil,
            share_with_display_name: binary() | nil | nil,
            token: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Nextcloud.Sharee do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct id: :required,
            label: :optional,
            metadata: :optional,
            name: :optional,
            type: :optional,
            value: :optional
    @type t() :: %Jido.Connect.Nextcloud.Sharee{
            id: binary(),
            label: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            type: integer() | nil | nil,
            value: map()
          }
  end

  public_api Jido.Connect.Nextcloud do
    @function files_destructive_pack: 0
    @function files_readonly_pack: 0
    @function files_write_pack: 0
    @function full_pack: 0
    @function office_pack: 0
    @function sharing_destructive_pack: 0
    @function sharing_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
