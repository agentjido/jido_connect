defmodule Jido.Connect.Google.Drive.Client.FileStorage do
  @moduledoc false

  alias Jido.Connect.{Data, Error}
  alias Jido.Connect.Google.Drive.{Fields, Normalizer}
  alias Jido.Connect.Google.Drive.Client.Files
  alias Jido.Connect.Google.Drive.FileStorageProjection, as: Projection

  @folder_type "application/vnd.google-apps.folder"

  def list_items(input, token) do
    parent_id = Map.get(input, :parent_id)
    all_drives? = not is_nil(parent_id) or input.include_shared

    params =
      input
      |> Map.take([:page_size, :page_token])
      |> Map.merge(%{
        query: list_query(parent_id, input),
        spaces: "drive",
        corpora: "user",
        supports_all_drives: all_drives?,
        include_items_from_all_drives: all_drives?,
        fields: preset(Fields.file_list_presets(), input.include_permissions)
      })

    with {:ok, %{files: items, next_page_token: cursor}} <-
           Files.list_files(params, token, item_normalizer(input.include_permissions)) do
      {:ok, %{items: items, next_page_token: cursor}}
    end
  end

  def get_item(input, token) do
    with {:ok, item} <-
           input.item_id
           |> file_params(input.include_permissions)
           |> Files.get_file(token, item_normalizer(input.include_permissions)) do
      {:ok, %{item: item}}
    end
  end

  def move_item(input, token) do
    with {:ok, source} <- Files.get_file(file_params(input.item_id, false), token),
         {:ok, destination} <-
           Files.get_file(file_params(input.destination_parent_id, false), token),
         :ok <- validate_destination(source, destination),
         {:ok, moved} <- replace_parents(source, destination.file_id, token) do
      {:ok, %{item: Projection.item(moved, false)}}
    end
  end

  defp item_normalizer(include_permissions?) do
    fn payload ->
      with {:ok, file} <- Normalizer.file(payload) do
        permissions_available? =
          include_permissions? and is_list(Data.get(payload, "permissions"))

        {:ok, Projection.read_item(file, permissions_available?)}
      end
    end
  end

  defp list_query(parent_id, input) do
    [
      parent_query(parent_id, input.include_shared),
      "trashed = #{input.trashed}",
      kind_query(Map.get(input, :kind))
    ]
    |> Enum.reject(&is_nil/1)
    |> Enum.join(" and ")
  end

  defp parent_query(nil, false), do: parent_term("root")
  defp parent_query(nil, true), do: nil
  defp parent_query(parent_id, false), do: parent_term(parent_id)

  defp parent_query(parent_id, true), do: "(#{parent_term(parent_id)} or sharedWithMe = true)"

  defp parent_term(parent_id) do
    escaped =
      parent_id
      |> String.replace("\\", "\\\\")
      |> String.replace("'", "\\'")

    "'#{escaped}' in parents"
  end

  defp kind_query(nil), do: nil
  defp kind_query("folder"), do: "mimeType = '#{@folder_type}'"
  defp kind_query("file"), do: "mimeType != '#{@folder_type}'"

  defp file_params(file_id, include_permissions?) do
    %{
      file_id: file_id,
      supports_all_drives: true,
      fields: preset(Fields.file_presets(), include_permissions?)
    }
  end

  defp preset(presets, true), do: presets.with_permissions
  defp preset(presets, false), do: presets.default

  defp validate_destination(source, destination) do
    if destination.mime_type == @folder_type and not destination.trashed? and
         source.file_id != destination.file_id do
      :ok
    else
      {:error,
       Error.validation("The destination must be a non-trashed folder other than the item itself",
         reason: :invalid_destination_parent,
         subject: :destination_parent_id
       )}
    end
  end

  defp replace_parents(%{parents: [destination_id]} = source, destination_id, _token),
    do: {:ok, source}

  defp replace_parents(source, destination_id, token) do
    Files.update_file(
      Map.merge(file_params(source.file_id, false), %{
        add_parents: if(destination_id not in source.parents, do: destination_id),
        remove_parents: source.parents |> Enum.reject(&(&1 == destination_id)) |> Enum.join(",")
      }),
      token
    )
  end
end
