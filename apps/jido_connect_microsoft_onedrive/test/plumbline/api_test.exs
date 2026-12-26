defmodule JidoConnectMicrosoftOnedrive.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.MicrosoftOnedrive.CatalogPacks do
    @spec admin() :: Jido.Connect.Catalog.Pack.t()
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec metadata() :: Jido.Connect.Catalog.Pack.t()
    @spec sharing() :: Jido.Connect.Catalog.Pack.t()
    @spec triage() :: Jido.Connect.Catalog.Pack.t()
    @spec write() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.MicrosoftOnedrive.DeltaToken do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct delta_link: :optional, delta_token: :optional, metadata: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.DeltaToken{
            delta_link: binary() | nil | nil,
            delta_token: binary() | nil | nil,
            metadata: map()
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Download do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct content_length: :optional,
            content_type: :optional,
            download_url: :optional,
            metadata: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.Download{
            content_length: integer() | nil | nil,
            content_type: binary() | nil | nil,
            download_url: binary() | nil | nil,
            metadata: map()
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Drive do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_date_time: :optional,
            description: :optional,
            drive_id: :required,
            drive_type: :optional,
            last_modified_date_time: :optional,
            metadata: :optional,
            name: :optional,
            owner: :optional,
            quota: :optional,
            web_url: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.Drive{
            created_date_time: binary() | nil | nil,
            description: binary() | nil | nil,
            drive_id: binary(),
            drive_type: binary() | nil | nil,
            last_modified_date_time: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            owner: map() | nil | nil,
            quota: map() | nil | nil,
            web_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.DriveItem do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_by: :optional,
            created_date_time: :optional,
            ctag: :optional,
            etag: :optional,
            file: :optional,
            folder: :optional,
            item_id: :required,
            last_modified_by: :optional,
            last_modified_date_time: :optional,
            metadata: :optional,
            name: :optional,
            parent_reference: :optional,
            permissions: :optional,
            size: :optional,
            thumbnails: :optional,
            web_url: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.DriveItem{
            created_by: map() | nil | nil,
            created_date_time: binary() | nil | nil,
            ctag: binary() | nil | nil,
            etag: binary() | nil | nil,
            file: map() | nil | nil,
            folder: map() | nil | nil,
            item_id: binary(),
            last_modified_by: map() | nil | nil,
            last_modified_date_time: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            parent_reference: map() | nil | nil,
            permissions: [
              %Jido.Connect.MicrosoftOnedrive.Permission{
                granted_to: map() | nil | nil,
                granted_to_identities: [map()],
                has_password: boolean() | nil | nil,
                inherited_from: map() | nil | nil,
                link:
                  %Jido.Connect.MicrosoftOnedrive.SharingLink{
                    application: map() | nil | nil,
                    link: binary() | nil | nil,
                    metadata: map(),
                    prevents_download: boolean() | nil | nil,
                    type: binary() | nil | nil,
                    web_html: binary() | nil | nil
                  }
                  | nil
                  | nil,
                metadata: map(),
                permission_id: binary(),
                roles: [binary()],
                share_id: binary() | nil | nil
              }
            ],
            size: integer() | nil | nil,
            thumbnails: [
              %Jido.Connect.MicrosoftOnedrive.Thumbnail{
                content_type: binary() | nil | nil,
                height: integer() | nil | nil,
                id: binary() | nil | nil,
                metadata: map(),
                source_item_id: binary() | nil | nil,
                url: binary() | nil | nil,
                width: integer() | nil | nil
              }
            ],
            web_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.DriveTarget do
    @spec children(map(), term()) ::
            {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec content(map(), term()) ::
            {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec delta(map(), term()) :: {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec item(map(), term()) :: {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec root(map()) :: {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec search(map(), String.t()) ::
            {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
    @spec upload(map(), term(), String.t()) ::
            {:error, Jido.Connect.Error.ConfigError.t()} | {:ok, String.t()}
  end

  public_api Jido.Connect.MicrosoftOnedrive.FileFacet do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct hashes: :optional, metadata: :optional, mime_type: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.FileFacet{
            hashes: map() | nil | nil,
            metadata: map(),
            mime_type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Folder do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct child_count: :optional, metadata: :optional, view: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.Folder{
            child_count: integer() | nil | nil,
            metadata: map(),
            view: map() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Normalizer do
    @spec delta_token(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.DeltaToken.t()}
    @spec download(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.Download.t()}
    @spec drive(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.Drive.t()}
    @spec drive_item(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.DriveItem.t()}
    @spec file_facet(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.FileFacet.t()}
    @spec folder(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.Folder.t()}
    @spec normalize_list([map()], (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, [struct()]}
    @spec page(map(), (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, %{items: [struct()], next_link: String.t() | nil}}
    @spec permission(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.Permission.t()}
    @spec sharing_link(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.SharingLink.t()}
    @spec thumbnail(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOnedrive.Thumbnail.t()}
  end

  public_api Jido.Connect.MicrosoftOnedrive.Permission do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct granted_to: :optional,
            granted_to_identities: :optional,
            has_password: :optional,
            inherited_from: :optional,
            link: :optional,
            metadata: :optional,
            permission_id: :required,
            roles: :optional,
            share_id: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.Permission{
            granted_to: map() | nil | nil,
            granted_to_identities: [map()],
            has_password: boolean() | nil | nil,
            inherited_from: map() | nil | nil,
            link:
              %Jido.Connect.MicrosoftOnedrive.SharingLink{
                application: map() | nil | nil,
                link: binary() | nil | nil,
                metadata: map(),
                prevents_download: boolean() | nil | nil,
                type: binary() | nil | nil,
                web_html: binary() | nil | nil
              }
              | nil
              | nil,
            metadata: map(),
            permission_id: binary(),
            roles: [binary()],
            share_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Privacy do
    @function personal_data_fields: 0
    @function raw_content_key?: 1
    @function storage_content_fields: 0
  end

  public_api Jido.Connect.MicrosoftOnedrive.ScopeResolver do
    @spec required_scopes(map(), map(), map()) :: [String.t()]
  end

  public_api Jido.Connect.MicrosoftOnedrive.SharingLink do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct application: :optional,
            link: :optional,
            metadata: :optional,
            prevents_download: :optional,
            type: :optional,
            web_html: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.SharingLink{
            application: map() | nil | nil,
            link: binary() | nil | nil,
            metadata: map(),
            prevents_download: boolean() | nil | nil,
            type: binary() | nil | nil,
            web_html: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive.Thumbnail do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct content_type: :optional,
            height: :optional,
            id: :optional,
            metadata: :optional,
            source_item_id: :optional,
            url: :optional,
            width: :optional
    @type t() :: %Jido.Connect.MicrosoftOnedrive.Thumbnail{
            content_type: binary() | nil | nil,
            height: integer() | nil | nil,
            id: binary() | nil | nil,
            metadata: map(),
            source_item_id: binary() | nil | nil,
            url: binary() | nil | nil,
            width: integer() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOnedrive do
    @function admin_pack: 0
    @function destructive_pack: 0
    @function metadata_pack: 0
    @function sharing_pack: 0
    @function triage_pack: 0
    @function write_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
