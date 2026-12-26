defmodule Jido.Connect.Google.Drive.Client.Changes do
  @moduledoc "Google Drive changes API boundary."

  alias Jido.Connect.Google.Drive.Client.{Params, Response, Transport}

  @doc "Calls the Google Drive `get_start_page_token` operation using the supplied request parameters."
  @spec get_start_page_token(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_start_page_token(params, access_token)
      when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/changes/startPageToken",
      params: Params.start_page_token_params(params)
    )
    |> Response.handle_start_page_token_response()
  end

  @doc "Calls the Google Drive `list_changes` operation with `page_token`."
  @spec list_changes(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_changes(%{page_token: page_token} = params, access_token)
      when is_binary(page_token) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/changes",
      params: Params.list_changes_params(params)
    )
    |> Response.handle_change_list_response()
  end

  @doc "Calls the Google Drive `watch_changes` operation with `page_token`."
  @spec watch_changes(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def watch_changes(%{page_token: page_token} = params, access_token)
      when is_binary(page_token) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/changes/watch",
      params: Params.watch_changes_params(params),
      json: Params.watch_channel_body(params)
    )
    |> Response.handle_channel_response()
  end
end
