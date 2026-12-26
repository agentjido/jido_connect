defmodule Jido.Connect.Google.Drive.Client.Params do
  @moduledoc "Google Drive request parameter helpers."

  alias Jido.Connect.{Data, Error}
  alias Jido.Connect.Google.Drive.Fields

  @max_multipart_upload_bytes 5 * 1024 * 1024
  @max_base64_upload_bytes 4 * div(@max_multipart_upload_bytes + 2, 3)
  @upload_too_large_message "Google Drive file uploads are limited to 5,242,880 bytes (5 MiB); larger files are not supported"
  @google_workspace_upload_message "Google Drive file uploads do not accept Google Workspace MIME types (application/vnd.google-apps.*); pass the media type of the bytes"
  @resource_key_header_token ~r/\A[A-Za-z0-9_-]+\z/
  @mime_type_regex ~r/\A[0-9A-Za-z][!#$%&'*+\-.^_`|~0-9A-Za-z]*\/[0-9A-Za-z][!#$%&'*+\-.^_`|~0-9A-Za-z]*\z/

  @default_change_fields [
    "fileId",
    "removed",
    "time",
    "driveId",
    "changeType",
    "file(#{Fields.file_metadata()})"
  ]

  @doc "Default file metadata fields used by read actions."
  defdelegate default_file_fields, to: Fields, as: :file_metadata

  @doc "Default permission metadata fields used by permission actions."
  defdelegate default_permission_fields, to: Fields, as: :permission_metadata

  @doc "Default revision metadata fields used by revision actions."
  defdelegate default_revision_fields, to: Fields, as: :revision_metadata

  @doc "Default comment metadata fields used by comment actions."
  defdelegate default_comment_fields, to: Fields, as: :comment_metadata

  @doc "Default reply metadata fields used by reply actions."
  defdelegate default_reply_fields, to: Fields, as: :reply_metadata

  @doc "Default shared-drive metadata fields used by shared-drive actions."
  defdelegate default_shared_drive_fields, to: Fields, as: :shared_drive_metadata

  @doc "Default about metadata fields used by Drive about reads."
  defdelegate default_about_fields, to: Fields, as: :about_metadata

  @doc "Default change metadata fields used by Drive change pollers."
  @spec default_change_fields() :: String.t()
  def default_change_fields, do: Enum.join(@default_change_fields, ",")

  @doc "Builds query params for `files.list`."
  @spec list_files_params(map()) :: map()
  def list_files_params(params) do
    %{
      q: Data.get(params, :query),
      pageSize: Data.get(params, :page_size, 25),
      pageToken: Data.get(params, :page_token),
      fields: Data.get(params, :fields, list_fields()),
      orderBy: Data.get(params, :order_by),
      spaces: Data.get(params, :spaces, "drive"),
      corpora: Data.get(params, :corpora),
      driveId: Data.get(params, :drive_id),
      includePermissionsForView: Data.get(params, :include_permissions_for_view),
      includeItemsFromAllDrives: Data.get(params, :include_items_from_all_drives),
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `files.get`."
  @spec get_file_params(map()) :: map()
  def get_file_params(params) do
    %{
      fields: Data.get(params, :fields, default_file_fields()),
      includePermissionsForView: Data.get(params, :include_permissions_for_view),
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `about.get`."
  @spec about_params(map()) :: map()
  def about_params(params) do
    %{
      fields: Data.get(params, :fields, default_about_fields())
    }
    |> Data.compact()
  end

  @doc "Builds query params for file create/copy/update responses."
  @spec file_mutation_params(map()) :: map()
  def file_mutation_params(params) do
    %{
      fields: Data.get(params, :fields, default_file_fields()),
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for multipart file uploads."
  @spec file_upload_params(map()) :: map()
  def file_upload_params(params) do
    params
    |> file_mutation_params()
    |> Map.put(:fields, file_upload_fields(params))
    |> Map.put(:uploadType, "multipart")
  end

  @doc "Validates the Google Drive multipart upload size limit."
  def validate_file_upload_size(content) when is_binary(content) do
    if byte_size(content) <= @max_multipart_upload_bytes do
      :ok
    else
      {:error,
       Error.validation(@upload_too_large_message,
         reason: :upload_too_large,
         subject: :content,
         details: %{
           actual_bytes: byte_size(content),
           max_bytes: @max_multipart_upload_bytes
         }
       )}
    end
  end

  @doc "Checks the Base64 size before decoding a Google Drive multipart upload."
  def validate_file_upload_base64_size(content_base64) when is_binary(content_base64) do
    if oversized_base64_content?(content_base64, 0) do
      {:error,
       Error.validation(@upload_too_large_message,
         reason: :upload_too_large,
         subject: :content_base64,
         details: %{
           encoded_bytes: byte_size(content_base64),
           max_decoded_bytes: @max_multipart_upload_bytes
         }
       )}
    else
      :ok
    end
  end

  @doc """
  Validates the media MIME type for a Google Drive multipart upload.

  Google Workspace types (`application/vnd.google-apps.*`, in any case) are
  rejected: Drive answered uploads typed as a document, a spreadsheet or Apps
  Script JSON with 400 and turned a folder-typed upload into an empty folder.
  """
  def validate_file_upload_mime_type(mime_type) when is_binary(mime_type) do
    cond do
      not Regex.match?(@mime_type_regex, mime_type) or String.contains?(mime_type, "*") ->
        invalid_file_upload_mime_type()

      mime_type |> String.downcase() |> String.starts_with?("application/vnd.google-apps.") ->
        {:error,
         Error.validation(@google_workspace_upload_message,
           reason: :unsupported_mime_type,
           subject: :mime_type
         )}

      true ->
        :ok
    end
  end

  def validate_file_upload_mime_type(_mime_type), do: invalid_file_upload_mime_type()

  @doc "Builds a Google Drive multipart upload body."
  def file_upload_multipart_body(params) do
    boundary =
      "jido-connect-drive-" <> Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)

    mime_type = Data.get(params, :mime_type, "application/octet-stream")
    metadata = params |> file_metadata_body() |> Jason.encode!()
    content = Data.get(params, :content)

    body = [
      "--",
      boundary,
      "\r\n",
      "Content-Type: application/json; charset=UTF-8\r\n\r\n",
      metadata,
      "\r\n",
      "--",
      boundary,
      "\r\n",
      "Content-Type: ",
      mime_type,
      "\r\n\r\n",
      content,
      "\r\n",
      "--",
      boundary,
      "--\r\n"
    ]

    {IO.iodata_to_binary(body), "multipart/related; boundary=#{boundary}"}
  end

  defp file_upload_fields(params) do
    params
    |> Data.get(:fields, default_file_fields())
    |> ensure_file_response_fields()
  end

  defp ensure_file_response_fields(fields) when is_binary(fields) do
    fields
    |> top_level_field_selectors()
    |> Enum.reject(&(&1 in ["id", "name"]))
    |> then(&["id", "name" | &1])
    |> Enum.join(",")
  end

  defp ensure_file_response_fields(_fields), do: default_file_fields()

  defp top_level_field_selectors(fields) do
    {selectors, current, _depth} =
      fields
      |> String.to_charlist()
      |> Enum.reduce({[], [], 0}, fn
        ?,, {selectors, current, 0} ->
          {[Enum.reverse(current) | selectors], [], 0}

        ?(, {selectors, current, depth} ->
          {selectors, [?( | current], depth + 1}

        ?), {selectors, current, depth} when depth > 0 ->
          {selectors, [?) | current], depth - 1}

        character, {selectors, current, depth} ->
          {selectors, [character | current], depth}
      end)

    [Enum.reverse(current) | selectors]
    |> Enum.reverse()
    |> Enum.map(&(&1 |> List.to_string() |> String.trim()))
    |> Enum.reject(&(&1 == ""))
  end

  defp oversized_base64_content?(_content_base64, size)
       when size > @max_base64_upload_bytes,
       do: true

  defp oversized_base64_content?(<<>>, _size), do: false

  defp oversized_base64_content?(<<whitespace, rest::binary>>, size)
       when whitespace in [?\s, ?\t, ?\r, ?\n] do
    oversized_base64_content?(rest, size)
  end

  defp oversized_base64_content?(<<_byte, rest::binary>>, size) do
    oversized_base64_content?(rest, size + 1)
  end

  defp invalid_file_upload_mime_type do
    {:error,
     Error.validation("Google Drive file upload MIME type is invalid",
       reason: :invalid_mime_type,
       subject: :mime_type
     )}
  end

  @doc "Builds query params for metadata updates."
  @spec file_update_params(map()) :: map()
  def file_update_params(params) do
    params
    |> file_mutation_params()
    |> Map.merge(
      %{
        addParents: Data.get(params, :add_parents),
        removeParents: Data.get(params, :remove_parents)
      }
      |> Data.compact()
    )
  end

  @doc "Builds query params for Google Workspace file exports."
  @spec file_export_params(map()) :: map()
  def file_export_params(params) do
    %{
      mimeType: Data.get(params, :mime_type)
    }
    |> Data.compact()
  end

  @doc "Builds query params for raw file downloads."
  @spec file_download_params(map()) :: map()
  def file_download_params(params) do
    %{
      alt: "media",
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for the size read that precedes a download with `max_bytes`."
  @spec file_size_params(map()) :: map()
  def file_size_params(params) do
    %{
      fields: "size,mimeType",
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc """
  Builds the `X-Goog-Drive-Resource-Keys` header for a request on one file.

  Returns `{:ok, [{"x-goog-drive-resource-keys", "<fileId>/<resourceKey>"}]}`
  when `params` carry a `:resource_key`, and `{:ok, []}` when the key is absent
  or `""`. The header separates pairs with `,` and ID from key with `/`, so a
  key or file ID with characters other than letters, digits, `-` and `_`
  returns a validation error before any request. The error does not contain
  the key. The key travels only in this header, never in the query string.
  """
  def resource_key_headers(params) do
    case Data.get(params, :resource_key) do
      key when key in [nil, ""] ->
        {:ok, []}

      key ->
        file_id = Data.get(params, :file_id)

        with :ok <- resource_key_header_token(key, :resource_key),
             :ok <- resource_key_header_token(file_id, :file_id) do
          {:ok, [{"x-goog-drive-resource-keys", "#{file_id}/#{key}"}]}
        end
    end
  end

  defp resource_key_header_token(value, subject) do
    if is_binary(value) and Regex.match?(@resource_key_header_token, value),
      do: :ok,
      else: invalid_resource_key_header(subject)
  end

  defp invalid_resource_key_header(:resource_key) do
    {:error,
     Error.validation("Google Drive resource key must contain only letters, digits, - and _",
       reason: :invalid_resource_key,
       subject: :resource_key
     )}
  end

  defp invalid_resource_key_header(:file_id) do
    {:error,
     Error.validation(
       "Google Drive file ID sent with a resource key must contain only letters, digits, - and _",
       reason: :invalid_file_id,
       subject: :file_id
     )}
  end

  @doc "Builds query params for file deletes."
  @spec file_delete_params(map()) :: map()
  def file_delete_params(params) do
    %{
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds a metadata JSON body for file create/copy/update requests."
  @spec file_metadata_body(map()) :: map()
  def file_metadata_body(params) do
    %{
      name: Data.get(params, :name),
      mimeType: Data.get(params, :mime_type),
      description: Data.get(params, :description),
      parents: Data.get(params, :parents),
      starred: Data.get(params, :starred)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `permissions.list`."
  @spec list_permissions_params(map()) :: map()
  def list_permissions_params(params) do
    %{
      pageSize: Data.get(params, :page_size, 100),
      pageToken: Data.get(params, :page_token),
      fields: Data.get(params, :fields, permission_list_fields()),
      supportsAllDrives: Data.get(params, :supports_all_drives),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `permissions.create`."
  @spec create_permission_params(map()) :: map()
  def create_permission_params(params) do
    %{
      fields: Data.get(params, :fields, default_permission_fields()),
      sendNotificationEmail: Data.get(params, :send_notification_email),
      emailMessage: Data.get(params, :email_message),
      transferOwnership: Data.get(params, :transfer_ownership),
      supportsAllDrives: Data.get(params, :supports_all_drives),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `permissions.get`."
  @spec get_permission_params(map()) :: map()
  def get_permission_params(params) do
    %{
      fields: Data.get(params, :fields, default_permission_fields()),
      supportsAllDrives: Data.get(params, :supports_all_drives),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `permissions.update`."
  @spec update_permission_params(map()) :: map()
  def update_permission_params(params) do
    %{
      fields: Data.get(params, :fields, default_permission_fields()),
      removeExpiration: Data.get(params, :remove_expiration),
      transferOwnership: Data.get(params, :transfer_ownership),
      supportsAllDrives: Data.get(params, :supports_all_drives),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `permissions.delete`."
  @spec delete_permission_params(map()) :: map()
  def delete_permission_params(params) do
    %{
      supportsAllDrives: Data.get(params, :supports_all_drives),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for permission create requests."
  @spec permission_body(map()) :: map()
  def permission_body(params) do
    %{
      type: Data.get(params, :type),
      role: Data.get(params, :role),
      emailAddress: Data.get(params, :email_address),
      domain: Data.get(params, :domain),
      allowFileDiscovery: Data.get(params, :allow_file_discovery),
      expirationTime: Data.get(params, :expiration_time)
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for permission update requests."
  @spec permission_update_body(map()) :: map()
  def permission_update_body(params) do
    %{
      role: Data.get(params, :role),
      allowFileDiscovery: Data.get(params, :allow_file_discovery),
      expirationTime: Data.get(params, :expiration_time)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `revisions.list`."
  @spec list_revisions_params(map()) :: map()
  def list_revisions_params(params) do
    %{
      pageSize: Data.get(params, :page_size, 100),
      pageToken: Data.get(params, :page_token),
      fields: Data.get(params, :fields, revision_list_fields())
    }
    |> Data.compact()
  end

  @doc "Builds query params for `revisions.get`."
  @spec get_revision_params(map()) :: map()
  def get_revision_params(params) do
    %{
      fields: Data.get(params, :fields, default_revision_fields()),
      acknowledgeAbuse: Data.get(params, :acknowledge_abuse)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `revisions.update`."
  @spec update_revision_params(map()) :: map()
  def update_revision_params(params) do
    %{
      fields: Data.get(params, :fields, default_revision_fields())
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for revision update requests."
  @spec revision_body(map()) :: map()
  def revision_body(params) do
    %{
      keepForever: Data.get(params, :keep_forever),
      published: Data.get(params, :published),
      publishAuto: Data.get(params, :publish_auto),
      publishedOutsideDomain: Data.get(params, :published_outside_domain)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `comments.list`."
  @spec list_comments_params(map()) :: map()
  def list_comments_params(params) do
    %{
      fields: Data.get(params, :fields, comment_list_fields()),
      includeDeleted: Data.get(params, :include_deleted),
      pageSize: Data.get(params, :page_size, 100),
      pageToken: Data.get(params, :page_token),
      startModifiedTime: Data.get(params, :start_modified_time)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `comments.get`."
  @spec get_comment_params(map()) :: map()
  def get_comment_params(params) do
    %{
      fields: Data.get(params, :fields, default_comment_fields()),
      includeDeleted: Data.get(params, :include_deleted)
    }
    |> Data.compact()
  end

  @doc "Builds query params for comment create/update responses."
  @spec comment_mutation_params(map()) :: map()
  def comment_mutation_params(params) do
    %{
      fields: Data.get(params, :fields, default_comment_fields())
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for comment create/update requests."
  @spec comment_body(map()) :: map()
  def comment_body(params) do
    %{
      content: Data.get(params, :content),
      anchor: Data.get(params, :anchor),
      quotedFileContent: Data.get(params, :quoted_file_content)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `replies.list`."
  @spec list_replies_params(map()) :: map()
  def list_replies_params(params) do
    %{
      fields: Data.get(params, :fields, reply_list_fields()),
      includeDeleted: Data.get(params, :include_deleted),
      pageSize: Data.get(params, :page_size, 100),
      pageToken: Data.get(params, :page_token)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `replies.get`."
  @spec get_reply_params(map()) :: map()
  def get_reply_params(params) do
    %{
      fields: Data.get(params, :fields, default_reply_fields()),
      includeDeleted: Data.get(params, :include_deleted)
    }
    |> Data.compact()
  end

  @doc "Builds query params for reply create/update responses."
  @spec reply_mutation_params(map()) :: map()
  def reply_mutation_params(params) do
    %{
      fields: Data.get(params, :fields, default_reply_fields())
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for reply create/update requests."
  @spec reply_body(map()) :: map()
  def reply_body(params) do
    %{
      content: Data.get(params, :content),
      action: Data.get(params, :action)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.list`."
  @spec list_shared_drives_params(map()) :: map()
  def list_shared_drives_params(params) do
    %{
      fields: Data.get(params, :fields, shared_drive_list_fields()),
      pageSize: Data.get(params, :page_size, 100),
      pageToken: Data.get(params, :page_token),
      q: Data.get(params, :query),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.get`."
  @spec get_shared_drive_params(map()) :: map()
  def get_shared_drive_params(params) do
    %{
      fields: Data.get(params, :fields, default_shared_drive_fields()),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.create`."
  @spec create_shared_drive_params(map()) :: map()
  def create_shared_drive_params(params) do
    %{
      fields: Data.get(params, :fields, default_shared_drive_fields()),
      requestId: Data.get(params, :request_id)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.update`."
  @spec update_shared_drive_params(map()) :: map()
  def update_shared_drive_params(params) do
    %{
      fields: Data.get(params, :fields, default_shared_drive_fields()),
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.delete`."
  @spec delete_shared_drive_params(map()) :: map()
  def delete_shared_drive_params(params) do
    %{
      useDomainAdminAccess: Data.get(params, :use_domain_admin_access),
      allowItemDeletion: Data.get(params, :allow_item_deletion)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `drives.hide` and `drives.unhide`."
  @spec shared_drive_visibility_params(map()) :: map()
  def shared_drive_visibility_params(params) do
    %{
      fields: Data.get(params, :fields, default_shared_drive_fields())
    }
    |> Data.compact()
  end

  @doc "Builds a JSON body for shared-drive create/update requests."
  @spec shared_drive_body(map()) :: map()
  def shared_drive_body(params) do
    %{
      name: Data.get(params, :name),
      colorRgb: Data.get(params, :color_rgb),
      themeId: Data.get(params, :theme_id),
      restrictions: Data.get(params, :restrictions)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `changes.getStartPageToken`."
  @spec start_page_token_params(map()) :: map()
  def start_page_token_params(params) do
    %{
      driveId: Data.get(params, :drive_id),
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `changes.list`."
  @spec list_changes_params(map()) :: map()
  def list_changes_params(params) do
    %{
      pageToken: Data.get(params, :page_token),
      pageSize: Data.get(params, :page_size, 100),
      fields: Data.get(params, :fields, change_list_fields()),
      spaces: Data.get(params, :spaces, "drive"),
      driveId: Data.get(params, :drive_id),
      includeItemsFromAllDrives: Data.get(params, :include_items_from_all_drives),
      includeRemoved: Data.get(params, :include_removed),
      restrictToMyDrive: Data.get(params, :restrict_to_my_drive),
      supportsAllDrives: Data.get(params, :supports_all_drives)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `changes.watch`."
  @spec watch_changes_params(map()) :: map()
  def watch_changes_params(params) do
    %{
      driveId: Data.get(params, :drive_id),
      includeCorpusRemovals: Data.get(params, :include_corpus_removals),
      includeItemsFromAllDrives: Data.get(params, :include_items_from_all_drives),
      includeRemoved: Data.get(params, :include_removed),
      pageSize: Data.get(params, :page_size),
      pageToken: Data.get(params, :page_token),
      restrictToMyDrive: Data.get(params, :restrict_to_my_drive),
      spaces: Data.get(params, :spaces),
      supportsAllDrives: Data.get(params, :supports_all_drives),
      includePermissionsForView: Data.get(params, :include_permissions_for_view),
      includeLabels: Data.get(params, :include_labels)
    }
    |> Data.compact()
  end

  @doc "Builds query params for `files.watch`."
  @spec watch_file_params(map()) :: map()
  def watch_file_params(params) do
    %{
      supportsAllDrives: Data.get(params, :supports_all_drives),
      acknowledgeAbuse: Data.get(params, :acknowledge_abuse),
      includePermissionsForView: Data.get(params, :include_permissions_for_view),
      includeLabels: Data.get(params, :include_labels)
    }
    |> Data.compact()
  end

  @doc "Builds a channel JSON body for Drive watch requests."
  @spec watch_channel_body(map()) :: map()
  def watch_channel_body(params) do
    %{
      id: Data.get(params, :channel_id),
      type: normalize_channel_type(Data.get(params, :channel_type, "web_hook")),
      address: Data.get(params, :address),
      token: Data.get(params, :token),
      expiration: Data.get(params, :expiration_ms),
      payload: Data.get(params, :payload),
      params: Data.get(params, :delivery_params)
    }
    |> Data.compact()
  end

  @doc "Builds a channel JSON body for `channels.stop`."
  @spec stop_channel_body(map()) :: map()
  def stop_channel_body(params) do
    %{
      id: Data.get(params, :channel_id),
      resourceId: Data.get(params, :resource_id)
    }
    |> Data.compact()
  end

  defp list_fields, do: Fields.file_list()

  defp permission_list_fields, do: Fields.permission_list()

  defp revision_list_fields, do: Fields.revision_list()

  defp comment_list_fields, do: Fields.comment_list()

  defp reply_list_fields, do: Fields.reply_list()

  defp shared_drive_list_fields, do: Fields.shared_drive_list()

  defp change_list_fields,
    do: "nextPageToken,newStartPageToken,changes(#{default_change_fields()})"

  defp normalize_channel_type("webhook"), do: "web_hook"
  defp normalize_channel_type(type), do: type
end
