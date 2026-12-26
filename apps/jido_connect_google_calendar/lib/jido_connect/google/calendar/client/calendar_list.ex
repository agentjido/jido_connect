defmodule Jido.Connect.Google.Calendar.Client.CalendarList do
  @moduledoc "Google Calendar calendarList API boundary."

  alias Jido.Connect.Google.Calendar.Client.{Params, Response, Transport}

  @doc "Calls the Google Calendar `list_calendars` operation using the supplied request parameters."
  @spec list_calendars(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_calendars(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/v3/users/me/calendarList", params: Params.list_calendars_params(params))
    |> Response.handle_calendar_list_response()
  end

  @doc "Calls the Google Calendar `get_calendar_list_entry` operation with `calendar_id`."
  @spec get_calendar_list_entry(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_calendar_list_entry(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/users/me/calendarList/#{encode_id(calendar_id)}",
      params: Params.get_calendar_params(params)
    )
    |> Response.handle_calendar_response()
  end

  @doc "Calls the Google Calendar `create_calendar_list_entry` operation with `calendar_id`."
  @spec create_calendar_list_entry(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_calendar_list_entry(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/users/me/calendarList",
      params: Params.calendar_list_mutation_params(params),
      json: Params.calendar_list_entry_body(params)
    )
    |> Response.handle_calendar_response()
  end

  @doc "Calls the Google Calendar `patch_calendar_list_entry` operation with `calendar_id`."
  @spec patch_calendar_list_entry(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def patch_calendar_list_entry(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/v3/users/me/calendarList/#{encode_id(calendar_id)}",
      params: Params.calendar_list_mutation_params(params),
      json: Params.calendar_list_entry_body(params)
    )
    |> Response.handle_calendar_response()
  end

  @doc "Calls the Google Calendar `update_calendar_list_entry` operation with `calendar_id`."
  @spec update_calendar_list_entry(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_calendar_list_entry(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.put(
      url: "/v3/users/me/calendarList/#{encode_id(calendar_id)}",
      params: Params.calendar_list_mutation_params(params),
      json: Params.calendar_list_entry_body(params)
    )
    |> Response.handle_calendar_response()
  end

  @doc "Calls the Google Calendar `delete_calendar_list_entry` operation with `calendar_id`."
  @spec delete_calendar_list_entry(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_calendar_list_entry(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/v3/users/me/calendarList/#{encode_id(calendar_id)}")
    |> Response.handle_calendar_list_delete_response(params)
  end

  @doc "Calls the Google Calendar `watch_calendar_list` operation using the supplied request parameters."
  @spec watch_calendar_list(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def watch_calendar_list(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/v3/users/me/calendarList/watch", json: Params.watch_channel_body(params))
    |> Response.handle_channel_response()
  end

  defp encode_id(id), do: URI.encode(id, &URI.char_unreserved?/1)
end
