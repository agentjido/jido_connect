defmodule Jido.Connect.Google.Drive.Client.SharedDrives do
  @moduledoc "Google Drive shared drives API boundary."

  alias Jido.Connect.Google.Drive.Client.{Params, Response, Transport}

  @doc "Calls the Google Drive `list_shared_drives` operation using the supplied request parameters."
  @spec list_shared_drives(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_shared_drives(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/v3/drives", params: Params.list_shared_drives_params(params))
    |> Response.handle_shared_drive_list_response()
  end

  @doc "Calls the Google Drive `get_shared_drive` operation with `shared_drive_id`."
  @spec get_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_shared_drive(%{shared_drive_id: shared_drive_id} = params, access_token)
      when is_binary(shared_drive_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/drives/#{encode_id(shared_drive_id)}",
      params: Params.get_shared_drive_params(params)
    )
    |> Response.handle_shared_drive_response()
  end

  @doc "Calls the Google Drive `create_shared_drive` operation with `request_id`, `name`."
  @spec create_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_shared_drive(%{request_id: request_id, name: name} = params, access_token)
      when is_binary(request_id) and is_binary(name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/drives",
      params: Params.create_shared_drive_params(params),
      json: Params.shared_drive_body(params)
    )
    |> Response.handle_shared_drive_response()
  end

  @doc "Calls the Google Drive `update_shared_drive` operation with `shared_drive_id`."
  @spec update_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_shared_drive(%{shared_drive_id: shared_drive_id} = params, access_token)
      when is_binary(shared_drive_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/v3/drives/#{encode_id(shared_drive_id)}",
      params: Params.update_shared_drive_params(params),
      json: Params.shared_drive_body(params)
    )
    |> Response.handle_shared_drive_response()
  end

  @doc "Calls the Google Drive `delete_shared_drive` operation with `shared_drive_id`."
  @spec delete_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_shared_drive(%{shared_drive_id: shared_drive_id} = params, access_token)
      when is_binary(shared_drive_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(
      url: "/v3/drives/#{encode_id(shared_drive_id)}",
      params: Params.delete_shared_drive_params(params)
    )
    |> Response.handle_shared_drive_delete_response(params)
  end

  @doc "Calls the Google Drive `hide_shared_drive` operation with `shared_drive_id`."
  @spec hide_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def hide_shared_drive(%{shared_drive_id: shared_drive_id} = params, access_token)
      when is_binary(shared_drive_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/drives/#{encode_id(shared_drive_id)}/hide",
      params: Params.shared_drive_visibility_params(params)
    )
    |> Response.handle_shared_drive_response()
  end

  @doc "Calls the Google Drive `unhide_shared_drive` operation with `shared_drive_id`."
  @spec unhide_shared_drive(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def unhide_shared_drive(%{shared_drive_id: shared_drive_id} = params, access_token)
      when is_binary(shared_drive_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/drives/#{encode_id(shared_drive_id)}/unhide",
      params: Params.shared_drive_visibility_params(params)
    )
    |> Response.handle_shared_drive_response()
  end

  defp encode_id(id), do: URI.encode(id, &URI.char_unreserved?/1)
end
