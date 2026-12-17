defmodule Jido.Connect.Google.Drive.FileStorageProjection do
  @moduledoc false

  alias Jido.Connect.Data

  @folder_type "application/vnd.google-apps.folder"

  def read_item(file, permissions_available?) do
    file
    |> item(permissions_available?)
    |> Map.put(:owners, Enum.map(file.owners, &owner/1))
  end

  def item(file, permissions_available?) do
    %{
      id: file.file_id,
      name: file.name,
      kind: if(file.mime_type == @folder_type, do: "folder", else: "file"),
      mime_type: file.mime_type,
      parent_ids: file.parents,
      web_url: file.web_view_link,
      icon_url: file.icon_link,
      description: file.description,
      size_bytes: file.size,
      created_at: file.created_time,
      modified_at: file.modified_time,
      shared: if(is_nil(file.drive_id), do: file.shared?),
      trashed: file.trashed?,
      permissions: if(permissions_available?, do: Enum.map(file.permissions, &permission/1))
    }
  end

  defp owner(owner) do
    %{
      id: Data.get(owner, "permissionId"),
      display_name: Data.get(owner, "displayName"),
      email: Data.get(owner, "emailAddress"),
      avatar_url: Data.get(owner, "photoLink")
    }
  end

  defp permission(permission) do
    %{
      id: permission.permission_id,
      principal_type: principal_type(permission.type),
      role: role(permission.role),
      email: permission.email_address,
      domain: permission.domain,
      display_name: permission.display_name,
      discoverable: permission.allow_file_discovery?,
      deleted: permission.deleted?,
      expires_at: permission.expiration_time
    }
  end

  defp principal_type(type) when type in ["user", "group", "domain", "anyone"], do: type
  defp principal_type(_type), do: "unknown"

  defp role("owner"), do: "owner"
  defp role("organizer"), do: "manager"
  defp role(role) when role in ["writer", "fileOrganizer"], do: "editor"
  defp role("commenter"), do: "commenter"
  defp role("reader"), do: "viewer"
  defp role(_role), do: "unknown"
end
