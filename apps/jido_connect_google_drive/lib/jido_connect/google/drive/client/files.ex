defmodule Jido.Connect.Google.Drive.Client.Files do
  @moduledoc "Google Drive files API boundary."

  alias Jido.Connect.Google.Drive.{Client.Params, Client.Response, Client.Transport, Normalizer}

  def list_files(params, access_token) when is_map(params) and is_binary(access_token) do
    params
    |> Params.list_files_params()
    |> fetch_file_list(access_token)
    |> Response.handle_file_list_response()
  end

  @doc false
  def list_files(params, access_token, normalizer) do
    params
    |> Params.list_files_params(preserve_page_token?: true)
    |> fetch_file_list(access_token)
    |> Response.handle_file_list_response(normalizer)
  end

  defp fetch_file_list(query, access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/v3/files", params: query)
  end

  def get_file(params, access_token, normalizer \\ &Normalizer.file/1)

  def get_file(%{file_id: file_id} = params, access_token, normalizer)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/files/#{URI.encode(file_id, &URI.char_unreserved?/1)}",
      params: Params.get_file_params(params)
    )
    |> Response.handle_file_response(normalizer)
  end

  def create_file(%{name: name} = params, access_token)
      when is_binary(name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/files",
      params: Params.file_mutation_params(params),
      json: Params.file_metadata_body(params)
    )
    |> Response.handle_file_response()
  end

  def upload_file(%{name: name, content: content} = params, access_token)
      when is_binary(name) and is_binary(content) and is_binary(access_token) do
    mime_type = Map.get(params, :mime_type) || "application/octet-stream"

    with :ok <- Params.validate_file_upload_mime_type(mime_type),
         :ok <- Params.validate_file_upload_size(content) do
      params = Map.put(params, :mime_type, mime_type)
      {body, content_type} = Params.file_upload_multipart_body(params)

      access_token
      |> Transport.upload_request()
      |> Req.post(
        url: "/upload/drive/v3/files",
        params: Params.file_upload_params(params),
        headers: [{"content-type", content_type}],
        body: body
      )
      |> Response.handle_file_response()
    end
  end

  def create_folder(%{name: name} = params, access_token)
      when is_binary(name) and is_binary(access_token) do
    params
    |> Map.put(:mime_type, "application/vnd.google-apps.folder")
    |> create_file(access_token)
    |> Response.file_to_folder()
  end

  def copy_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/files/#{URI.encode(file_id, &URI.char_unreserved?/1)}/copy",
      params: Params.file_mutation_params(params),
      json: Params.file_metadata_body(params)
    )
    |> Response.handle_file_response()
  end

  def update_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/v3/files/#{URI.encode(file_id, &URI.char_unreserved?/1)}",
      params: Params.file_update_params(params),
      json: Params.file_metadata_body(params)
    )
    |> Response.handle_file_response()
  end

  def export_file(%{file_id: file_id, mime_type: mime_type} = params, access_token)
      when is_binary(file_id) and is_binary(mime_type) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/files/#{encode_id(file_id)}/export",
      params: Params.file_export_params(params),
      headers: [{"accept", mime_type}]
    )
    |> Response.handle_file_content_response(params)
  end

  def download_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/files/#{encode_id(file_id)}",
      params: Params.file_download_params(params),
      headers: [{"accept", "*/*"}]
    )
    |> Response.handle_file_content_response(params)
  end

  def delete_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(
      url: "/v3/files/#{encode_id(file_id)}",
      params: Params.file_delete_params(params)
    )
    |> Response.handle_file_delete_response(params)
  end

  def watch_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/files/#{encode_id(file_id)}/watch",
      params: Params.watch_file_params(params),
      json: Params.watch_channel_body(params)
    )
    |> Response.handle_channel_response()
  end

  defp encode_id(file_id), do: URI.encode(file_id, &URI.char_unreserved?/1)
end
