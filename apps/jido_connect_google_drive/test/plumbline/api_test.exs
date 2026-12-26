defmodule JidoConnectGoogleDrive.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Drive.About do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct app_installed?: :optional,
            export_formats: :optional,
            folder_color_palette: :optional,
            import_formats: :optional,
            max_upload_size: :optional,
            metadata: :optional,
            storage_quota: :optional,
            user: :optional
    @type t() :: %Jido.Connect.Google.Drive.About{
            app_installed?: boolean() | nil | nil,
            export_formats: map(),
            folder_color_palette: [binary()],
            import_formats: map(),
            max_upload_size: binary() | nil | nil,
            metadata: map(),
            storage_quota: map(),
            user: map()
          }
  end

  public_api Jido.Connect.Google.Drive.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec file_writer() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
    @spec watch() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Drive.Change do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct change_type: :optional,
            drive_id: :optional,
            file: :optional,
            file_id: :optional,
            metadata: :optional,
            removed?: :optional,
            time: :optional
    @type t() :: %Jido.Connect.Google.Drive.Change{
            change_type: binary() | nil | nil,
            drive_id: binary() | nil | nil,
            file:
              %Jido.Connect.Google.Drive.File{
                created_time: binary() | nil | nil,
                description: binary() | nil | nil,
                drive_id: binary() | nil | nil,
                file_id: binary(),
                icon_link: binary() | nil | nil,
                md5_checksum: binary() | nil | nil,
                metadata: map(),
                mime_type: binary() | nil | nil,
                modified_time: binary() | nil | nil,
                name: binary() | nil | nil,
                owners: [map()],
                parents: [binary()],
                permissions: [
                  %Jido.Connect.Google.Drive.Permission{
                    allow_file_discovery?: boolean() | nil | nil,
                    deleted?: boolean(),
                    display_name: binary() | nil | nil,
                    domain: binary() | nil | nil,
                    email_address: binary() | nil | nil,
                    expiration_time: binary() | nil | nil,
                    metadata: map(),
                    permission_id: binary(),
                    role: binary(),
                    type: binary()
                  }
                ],
                resource_key: binary() | nil | nil,
                shared?: boolean(),
                shortcut_target_id: binary() | nil | nil,
                shortcut_target_mime_type: binary() | nil | nil,
                shortcut_target_resource_key: binary() | nil | nil,
                size: integer() | nil | nil,
                starred?: boolean(),
                thumbnail_link: binary() | nil | nil,
                trashed?: boolean(),
                web_content_link: binary() | nil | nil,
                web_view_link: binary() | nil | nil
              }
              | nil
              | nil,
            file_id: binary() | nil | nil,
            metadata: map(),
            removed?: boolean(),
            time: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.Channel do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct address: :optional,
            channel_id: :required,
            expiration: :optional,
            kind: :optional,
            metadata: :optional,
            params: :optional,
            payload?: :optional,
            resource_id: :optional,
            resource_uri: :optional,
            token: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Google.Drive.Channel{
            address: binary() | nil | nil,
            channel_id: binary(),
            expiration: binary() | nil | nil,
            kind: binary() | nil | nil,
            metadata: map(),
            params: map(),
            payload?: boolean() | nil | nil,
            resource_id: binary() | nil | nil,
            resource_uri: binary() | nil | nil,
            token: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.Client.About do
    @spec get_about(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Changes do
    @spec get_start_page_token(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_changes(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec watch_changes(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Channels do
    @spec stop_channel(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Comments do
    @spec create_comment(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_comment(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_comment(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_comments(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_comment(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.ContentLimit do
    @function check_declared_size: 2
    @function check_received: 1
    @function max_bytes: 1
    @function receive_options: 1
  end

  public_api Jido.Connect.Google.Drive.Client.Files do
    @spec copy_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_folder(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec download_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec export_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_files(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec upload_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec watch_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Params do
    @function default_about_fields: 0
    @function default_comment_fields: 0
    @function default_file_fields: 0
    @function default_permission_fields: 0
    @function default_reply_fields: 0
    @function default_revision_fields: 0
    @function default_shared_drive_fields: 0
    @function file_upload_multipart_body: 1
    @function resource_key_headers: 1
    @function validate_file_upload_base64_size: 1
    @function validate_file_upload_mime_type: 1
    @function validate_file_upload_size: 1
    @spec about_params(map()) :: map()
    @spec comment_body(map()) :: map()
    @spec comment_mutation_params(map()) :: map()
    @spec create_permission_params(map()) :: map()
    @spec create_shared_drive_params(map()) :: map()
    @spec default_change_fields() :: String.t()
    @spec delete_permission_params(map()) :: map()
    @spec delete_shared_drive_params(map()) :: map()
    @spec file_delete_params(map()) :: map()
    @spec file_download_params(map()) :: map()
    @spec file_export_params(map()) :: map()
    @spec file_metadata_body(map()) :: map()
    @spec file_mutation_params(map()) :: map()
    @spec file_size_params(map()) :: map()
    @spec file_update_params(map()) :: map()
    @spec file_upload_params(map()) :: map()
    @spec get_comment_params(map()) :: map()
    @spec get_file_params(map()) :: map()
    @spec get_permission_params(map()) :: map()
    @spec get_reply_params(map()) :: map()
    @spec get_revision_params(map()) :: map()
    @spec get_shared_drive_params(map()) :: map()
    @spec list_changes_params(map()) :: map()
    @spec list_comments_params(map()) :: map()
    @spec list_files_params(map()) :: map()
    @spec list_permissions_params(map()) :: map()
    @spec list_replies_params(map()) :: map()
    @spec list_revisions_params(map()) :: map()
    @spec list_shared_drives_params(map()) :: map()
    @spec permission_body(map()) :: map()
    @spec permission_update_body(map()) :: map()
    @spec reply_body(map()) :: map()
    @spec reply_mutation_params(map()) :: map()
    @spec revision_body(map()) :: map()
    @spec shared_drive_body(map()) :: map()
    @spec shared_drive_visibility_params(map()) :: map()
    @spec start_page_token_params(map()) :: map()
    @spec stop_channel_body(map()) :: map()
    @spec update_permission_params(map()) :: map()
    @spec update_revision_params(map()) :: map()
    @spec update_shared_drive_params(map()) :: map()
    @spec watch_changes_params(map()) :: map()
    @spec watch_channel_body(map()) :: map()
    @spec watch_file_params(map()) :: map()
  end

  public_api Jido.Connect.Google.Drive.Client.Permissions do
    @spec create_permission(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_permission(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_permission(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_permissions(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_permission(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Replies do
    @spec create_reply(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_reply(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_reply(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_replies(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_reply(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Response do
    @spec file_to_folder({:error, term()} | {:ok, map()}) :: {:error, term()} | {:ok, map()}
    @spec handle_about_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_change_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_channel_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_channel_stop_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_file_content_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_file_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_file_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_file_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_permission_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_permission_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_permission_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_reply_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_reply_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_reply_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_revision_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_revision_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_revision_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_shared_drive_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_shared_drive_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_shared_drive_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_start_page_token_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Revisions do
    @spec delete_revision(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_revision(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_revisions(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_revision(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.SharedDrives do
    @spec create_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec hide_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_shared_drives(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec unhide_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_shared_drive(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec base_url() :: String.t()
    @spec media_request(String.t()) :: Req.Request.t()
    @spec request(String.t()) :: Req.Request.t()
    @spec upload_base_url() :: String.t()
    @spec upload_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Drive.Client do
    @function copy_file: 2
    @function create_comment: 2
    @function create_file: 2
    @function create_folder: 2
    @function create_permission: 2
    @function create_reply: 2
    @function create_shared_drive: 2
    @function delete_comment: 2
    @function delete_file: 2
    @function delete_permission: 2
    @function delete_reply: 2
    @function delete_revision: 2
    @function delete_shared_drive: 2
    @function download_file: 2
    @function export_file: 2
    @function get_about: 2
    @function get_comment: 2
    @function get_file: 2
    @function get_permission: 2
    @function get_reply: 2
    @function get_revision: 2
    @function get_shared_drive: 2
    @function get_start_page_token: 2
    @function hide_shared_drive: 2
    @function list_changes: 2
    @function list_comments: 2
    @function list_files: 2
    @function list_permissions: 2
    @function list_replies: 2
    @function list_revisions: 2
    @function list_shared_drives: 2
    @function stop_channel: 2
    @function unhide_shared_drive: 2
    @function update_comment: 2
    @function update_file: 2
    @function update_permission: 2
    @function update_reply: 2
    @function update_revision: 2
    @function update_shared_drive: 2
    @function upload_file: 2
    @function watch_changes: 2
    @function watch_file: 2
  end

  public_api Jido.Connect.Google.Drive.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct anchor: :optional,
            author: :optional,
            comment_id: :required,
            content: :optional,
            created_time: :optional,
            deleted?: :optional,
            html_content: :optional,
            kind: :optional,
            metadata: :optional,
            modified_time: :optional,
            quoted_file_content: :optional,
            replies: :optional,
            resolved?: :optional
    @type t() :: %Jido.Connect.Google.Drive.Comment{
            anchor: binary() | nil | nil,
            author: map() | nil | nil,
            comment_id: binary(),
            content: binary() | nil | nil,
            created_time: binary() | nil | nil,
            deleted?: boolean(),
            html_content: binary() | nil | nil,
            kind: binary() | nil | nil,
            metadata: map(),
            modified_time: binary() | nil | nil,
            quoted_file_content: map() | nil | nil,
            replies: [map()],
            resolved?: boolean()
          }
  end

  public_api Jido.Connect.Google.Drive.Fields do
    @spec about_metadata() :: String.t()
    @spec about_presets() :: map()
    @spec comment_list() :: String.t()
    @spec comment_list_presets() :: map()
    @spec comment_metadata() :: String.t()
    @spec comment_presets() :: map()
    @spec file_list() :: String.t()
    @spec file_list_presets() :: map()
    @spec file_list_with_permissions() :: String.t()
    @spec file_metadata() :: String.t()
    @spec file_presets() :: map()
    @spec file_with_permissions() :: String.t()
    @spec permission_list() :: String.t()
    @spec permission_list_presets() :: map()
    @spec permission_metadata() :: String.t()
    @spec permission_presets() :: map()
    @spec permission_views() :: [String.t()]
    @spec reply_list() :: String.t()
    @spec reply_list_presets() :: map()
    @spec reply_metadata() :: String.t()
    @spec reply_presets() :: map()
    @spec revision_list() :: String.t()
    @spec revision_list_presets() :: map()
    @spec revision_metadata() :: String.t()
    @spec revision_presets() :: map()
    @spec shared_drive_list() :: String.t()
    @spec shared_drive_list_presets() :: map()
    @spec shared_drive_metadata() :: String.t()
    @spec shared_drive_presets() :: map()
  end

  public_api Jido.Connect.Google.Drive.File do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_time: :optional,
            description: :optional,
            drive_id: :optional,
            file_id: :required,
            icon_link: :optional,
            md5_checksum: :optional,
            metadata: :optional,
            mime_type: :optional,
            modified_time: :optional,
            name: :optional,
            owners: :optional,
            parents: :optional,
            permissions: :optional,
            resource_key: :optional,
            shared?: :optional,
            shortcut_target_id: :optional,
            shortcut_target_mime_type: :optional,
            shortcut_target_resource_key: :optional,
            size: :optional,
            starred?: :optional,
            thumbnail_link: :optional,
            trashed?: :optional,
            web_content_link: :optional,
            web_view_link: :optional
    @type t() :: %Jido.Connect.Google.Drive.File{
            created_time: binary() | nil | nil,
            description: binary() | nil | nil,
            drive_id: binary() | nil | nil,
            file_id: binary(),
            icon_link: binary() | nil | nil,
            md5_checksum: binary() | nil | nil,
            metadata: map(),
            mime_type: binary() | nil | nil,
            modified_time: binary() | nil | nil,
            name: binary() | nil | nil,
            owners: [map()],
            parents: [binary()],
            permissions: [
              %Jido.Connect.Google.Drive.Permission{
                allow_file_discovery?: boolean() | nil | nil,
                deleted?: boolean(),
                display_name: binary() | nil | nil,
                domain: binary() | nil | nil,
                email_address: binary() | nil | nil,
                expiration_time: binary() | nil | nil,
                metadata: map(),
                permission_id: binary(),
                role: binary(),
                type: binary()
              }
            ],
            resource_key: binary() | nil | nil,
            shared?: boolean(),
            shortcut_target_id: binary() | nil | nil,
            shortcut_target_mime_type: binary() | nil | nil,
            shortcut_target_resource_key: binary() | nil | nil,
            size: integer() | nil | nil,
            starred?: boolean(),
            thumbnail_link: binary() | nil | nil,
            trashed?: boolean(),
            web_content_link: binary() | nil | nil,
            web_view_link: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.Folder do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_time: :optional,
            drive_id: :optional,
            folder_id: :required,
            metadata: :optional,
            modified_time: :optional,
            name: :optional,
            parents: :optional,
            permissions: :optional,
            shared?: :optional,
            trashed?: :optional,
            web_view_link: :optional
    @type t() :: %Jido.Connect.Google.Drive.Folder{
            created_time: binary() | nil | nil,
            drive_id: binary() | nil | nil,
            folder_id: binary(),
            metadata: map(),
            modified_time: binary() | nil | nil,
            name: binary() | nil | nil,
            parents: [binary()],
            permissions: [
              %Jido.Connect.Google.Drive.Permission{
                allow_file_discovery?: boolean() | nil | nil,
                deleted?: boolean(),
                display_name: binary() | nil | nil,
                domain: binary() | nil | nil,
                email_address: binary() | nil | nil,
                expiration_time: binary() | nil | nil,
                metadata: map(),
                permission_id: binary(),
                role: binary(),
                type: binary()
              }
            ],
            shared?: boolean(),
            trashed?: boolean(),
            web_view_link: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.Link do
    @spec parse(term()) :: {:error, Jido.Connect.Error.ValidationError.t()} | {:ok, t()}
    @type t() :: %{:file_id => String.t(), optional(:resource_key) => String.t()}
  end

  public_api Jido.Connect.Google.Drive.Normalizer do
    @spec about(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.About.t()}
    @spec change(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Change.t()}
    @spec channel(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Channel.t()}
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Comment.t()}
    @spec file(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.File.t()}
    @spec folder(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Folder.t()}
    @spec folder?(map()) :: boolean()
    @spec permission(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Permission.t()}
    @spec reply(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Reply.t()}
    @spec revision(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Drive.Revision.t()}
    @spec shared_drive(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Drive.SharedDrive.t()}
  end

  public_api Jido.Connect.Google.Drive.Permission do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct allow_file_discovery?: :optional,
            deleted?: :optional,
            display_name: :optional,
            domain: :optional,
            email_address: :optional,
            expiration_time: :optional,
            metadata: :optional,
            permission_id: :required,
            role: :required,
            type: :required
    @type t() :: %Jido.Connect.Google.Drive.Permission{
            allow_file_discovery?: boolean() | nil | nil,
            deleted?: boolean(),
            display_name: binary() | nil | nil,
            domain: binary() | nil | nil,
            email_address: binary() | nil | nil,
            expiration_time: binary() | nil | nil,
            metadata: map(),
            permission_id: binary(),
            role: binary(),
            type: binary()
          }
  end

  public_api Jido.Connect.Google.Drive.Reply do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct action: :optional,
            author: :optional,
            content: :optional,
            created_time: :optional,
            deleted?: :optional,
            html_content: :optional,
            kind: :optional,
            metadata: :optional,
            modified_time: :optional,
            reply_id: :required
    @type t() :: %Jido.Connect.Google.Drive.Reply{
            action: binary() | nil | nil,
            author: map() | nil | nil,
            content: binary() | nil | nil,
            created_time: binary() | nil | nil,
            deleted?: boolean(),
            html_content: binary() | nil | nil,
            kind: binary() | nil | nil,
            metadata: map(),
            modified_time: binary() | nil | nil,
            reply_id: binary()
          }
  end

  public_api Jido.Connect.Google.Drive.Revision do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct export_links: :optional,
            keep_forever?: :optional,
            kind: :optional,
            last_modifying_user: :optional,
            md5_checksum: :optional,
            metadata: :optional,
            mime_type: :optional,
            modified_time: :optional,
            original_filename: :optional,
            publish_auto?: :optional,
            published?: :optional,
            published_link: :optional,
            published_outside_domain?: :optional,
            revision_id: :required,
            size: :optional
    @type t() :: %Jido.Connect.Google.Drive.Revision{
            export_links: map(),
            keep_forever?: boolean(),
            kind: binary() | nil | nil,
            last_modifying_user: map() | nil | nil,
            md5_checksum: binary() | nil | nil,
            metadata: map(),
            mime_type: binary() | nil | nil,
            modified_time: binary() | nil | nil,
            original_filename: binary() | nil | nil,
            publish_auto?: boolean(),
            published?: boolean(),
            published_link: binary() | nil | nil,
            published_outside_domain?: boolean(),
            revision_id: binary(),
            size: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Drive.SharedDrive do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct background_image_file: :optional,
            background_image_link: :optional,
            capabilities: :optional,
            color_rgb: :optional,
            created_time: :optional,
            hidden?: :optional,
            kind: :optional,
            metadata: :optional,
            name: :required,
            org_unit_id: :optional,
            restrictions: :optional,
            shared_drive_id: :required,
            theme_id: :optional
    @type t() :: %Jido.Connect.Google.Drive.SharedDrive{
            background_image_file: map() | nil | nil,
            background_image_link: binary() | nil | nil,
            capabilities: map(),
            color_rgb: binary() | nil | nil,
            created_time: binary() | nil | nil,
            hidden?: boolean(),
            kind: binary() | nil | nil,
            metadata: map(),
            name: binary(),
            org_unit_id: binary() | nil | nil,
            restrictions: map(),
            shared_drive_id: binary(),
            theme_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Drive.Webhook do
    @function normalize_channel_notification: 1
    @function normalize_delivery: 1
    @function normalize_delivery: 2
    @function normalize_delivery: 3
    @function parse_headers: 1
    @function verify_delivery: 2
    @function verify_delivery: 3
    @function verify_token: 2
    @spec normalize_channel_notification(list() | map(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t() | map()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Drive do
    @function file_writer_pack: 0
    @function readonly_pack: 0
    @function watch_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
