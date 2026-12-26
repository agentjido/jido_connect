defmodule Jido.Connect.Google.Drive.Client.Files do
  @moduledoc "Google Drive files API boundary."

  alias Jido.Connect.Google.Drive.Client.{ContentLimit, Params, Response, Transport}

  @doc "Calls the Google Drive `list_files` operation using the supplied request parameters."
  @spec list_files(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_files(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/v3/files", params: Params.list_files_params(params))
    |> Response.handle_file_list_response()
  end

  @doc "Calls the Google Drive `get_file` operation with `file_id`."
  @spec get_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    with {:ok, resource_key_headers} <- Params.resource_key_headers(params) do
      access_token
      |> Transport.request()
      |> Req.get(
        url: "/v3/files/#{URI.encode(file_id, &URI.char_unreserved?/1)}",
        params: Params.get_file_params(params),
        headers: resource_key_headers
      )
      |> Response.handle_file_response()
    end
  end

  @doc "Calls the Google Drive `create_file` operation with `name`."
  @spec create_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  @doc "Calls the Google Drive `upload_file` operation with `name`, `content`."
  @spec upload_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  @doc "Calls the Google Drive `create_folder` operation with `name`."
  @spec create_folder(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_folder(%{name: name} = params, access_token)
      when is_binary(name) and is_binary(access_token) do
    params
    |> Map.put(:mime_type, "application/vnd.google-apps.folder")
    |> create_file(access_token)
    |> Response.file_to_folder()
  end

  @doc "Calls the Google Drive `copy_file` operation with `file_id`."
  @spec copy_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  @doc "Calls the Google Drive `update_file` operation with `file_id`."
  @spec update_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  @doc "Calls the Google Drive `export_file` operation with `file_id`, `mime_type`."
  @spec export_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def export_file(%{file_id: file_id, mime_type: mime_type} = params, access_token)
      when is_binary(file_id) and is_binary(mime_type) and is_binary(access_token) do
    with {:ok, max_bytes} <- ContentLimit.max_bytes(params),
         {:ok, resource_key_headers} <- Params.resource_key_headers(params) do
      access_token
      |> Transport.media_request()
      |> Req.get(
        [
          url: "/v3/files/#{encode_id(file_id)}/export",
          params: Params.file_export_params(params),
          headers: [{"accept", mime_type} | resource_key_headers]
        ] ++ ContentLimit.receive_options(max_bytes)
      )
      |> handle_content_response(params)
    end
  end

  @doc "Calls the Google Drive `download_file` operation with `file_id`."
  @spec download_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def download_file(%{file_id: file_id} = params, access_token)
      when is_binary(file_id) and is_binary(access_token) do
    with {:ok, max_bytes} <- ContentLimit.max_bytes(params),
         {:ok, resource_key_headers} <- Params.resource_key_headers(params),
         :ok <- check_declared_size(params, resource_key_headers, max_bytes, access_token) do
      access_token
      |> Transport.media_request()
      |> Req.get(
        [
          url: "/v3/files/#{encode_id(file_id)}",
          params: Params.file_download_params(params),
          headers: [{"accept", "*/*"} | resource_key_headers]
        ] ++ ContentLimit.receive_options(max_bytes)
      )
      |> handle_content_response(params)
    end
  end

  @doc "Calls the Google Drive `delete_file` operation with `file_id`."
  @spec delete_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  @doc "Calls the Google Drive `watch_file` operation with `file_id`."
  @spec watch_file(map(), String.t()) :: {:ok, map()} | {:error, term()}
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

  # With `max_bytes`, a download first reads the file's declared size with the
  # same resource key and shared-drive settings, so a file Drive declares
  # larger than the limit fails before its content is requested.
  defp check_declared_size(_params, _resource_key_headers, nil, _access_token), do: :ok

  defp check_declared_size(%{file_id: file_id} = params, resource_key_headers, max_bytes, token) do
    token
    |> Transport.request()
    |> Req.get(
      url: "/v3/files/#{encode_id(file_id)}",
      params: Params.file_size_params(params),
      headers: resource_key_headers
    )
    |> ContentLimit.check_declared_size(max_bytes)
  end

  defp handle_content_response(result, params) do
    with :ok <- ContentLimit.check_received(result) do
      Response.handle_file_content_response(result, params)
    end
  end

  defp encode_id(file_id), do: URI.encode(file_id, &URI.char_unreserved?/1)
end
