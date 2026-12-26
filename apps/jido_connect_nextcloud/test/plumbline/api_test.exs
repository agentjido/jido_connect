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
    @function list_shares: 1
    @spec capabilities(map()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec create_share(map(), map()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec delete_share(map(), String.t() | integer()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec get_share(map(), String.t() | integer()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec list_shares(map(), map()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec office_launch_token(map(), String.t() | integer(), String.t(), String.t()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec search_sharees(map(), map()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec update_share(map(), String.t() | integer(), map()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
  end

  public_api Jido.Connect.Nextcloud.Client.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec handle_error_response(term(), keyword()) :: {:error, term()}
    @spec invalid_success_response(String.t(), term()) :: {:error, term()}
    @spec request(Jido.Connect.Nextcloud.Client.Credentials.t(), keyword()) :: Req.Request.t()
    @spec request(Req.Request.t(), atom(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
  end

  public_api Jido.Connect.Nextcloud.Client.WebDAV do
    @function copy: 3
    @function move: 3
    @function propfind: 2
    @function search: 2
    @function upload: 3
    @spec copy(map(), String.t(), String.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec delete(map(), String.t()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec download(map(), String.t()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec mkcol(map(), String.t()) :: {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec move(map(), String.t(), String.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec propfind(map(), String.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec search(map(), String.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
    @spec upload(map(), String.t(), binary(), keyword()) ::
            {:error, Exception.t()} | {:ok, Req.Response.t()}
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
    @function poll: 2
    @spec init(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec poll(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Nextcloud.Normalizer do
    @function dav_node: 1
    @function dav_nodes: 1
    @spec dav_node(map(), keyword()) :: Jido.Connect.Nextcloud.FileNode.t() | nil
    @spec dav_nodes(binary(), keyword()) ::
            {:error, term()} | {:ok, [Jido.Connect.Nextcloud.FileNode.t()]}
    @spec ocs_data(term()) :: {:error, term()} | {:ok, term()}
    @spec office_capabilities(term()) :: map()
    @spec office_launch(map()) :: {:error, term()} | {:ok, map()}
    @spec public_map(term()) :: term()
    @spec share(map()) :: {:error, term()} | {:ok, Jido.Connect.Nextcloud.Share.t()}
    @spec sharee(map()) :: {:error, term()} | {:ok, Jido.Connect.Nextcloud.Sharee.t()}
    @spec sharees(list() | map()) :: {:error, term()} | {:ok, [Jido.Connect.Nextcloud.Sharee.t()]}
    @spec shares(list() | map()) :: {:error, term()} | {:ok, [Jido.Connect.Nextcloud.Share.t()]}
  end

  public_api Jido.Connect.Nextcloud.OAuth do
    @function exchange_code: 1
    @function refresh_token: 1
    @spec authorize_url(keyword()) :: String.t()
    @spec exchange_code(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec refresh_token(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Nextcloud.ScopeResolver do
    @spec required_scopes(map(), term(), term()) :: [String.t()]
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
