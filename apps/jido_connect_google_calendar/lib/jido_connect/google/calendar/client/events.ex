defmodule Jido.Connect.Google.Calendar.Client.Events do
  @moduledoc "Google Calendar events API boundary."

  alias Jido.Connect.Google.Calendar.Client.{Params, Response, Transport}

  @doc "Calls the Google Calendar `list_events` operation with `calendar_id`."
  @spec list_events(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_events(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events",
      params: Params.list_events_params(params)
    )
    |> Response.handle_event_list_response(params)
  end

  @doc "Calls the Google Calendar `list_event_instances` operation with `calendar_id`, `event_id`."
  @spec list_event_instances(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_event_instances(%{calendar_id: calendar_id, event_id: event_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(event_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/#{encode_id(event_id)}/instances",
      params: Params.event_instances_params(params)
    )
    |> Response.handle_event_list_response(params)
  end

  @doc "Calls the Google Calendar `watch_events` operation with `calendar_id`."
  @spec watch_events(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def watch_events(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/watch",
      params: Params.watch_events_params(params),
      json: Params.watch_channel_body(params)
    )
    |> Response.handle_channel_response()
  end

  @doc "Calls the Google Calendar `get_event` operation with `calendar_id`, `event_id`."
  @spec get_event(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_event(%{calendar_id: calendar_id, event_id: event_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(event_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/#{encode_id(event_id)}",
      params: Params.get_event_params(params)
    )
    |> Response.handle_event_response(params)
  end

  @doc "Calls the Google Calendar `create_event` operation with `calendar_id`."
  @spec create_event(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_event(%{calendar_id: calendar_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events",
      params: Params.event_mutation_params(params),
      json: Params.event_create_body(params)
    )
    |> Response.handle_event_response(params)
  end

  @doc "Calls the Google Calendar `update_event` operation with `calendar_id`, `event_id`."
  @spec update_event(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_event(%{calendar_id: calendar_id, event_id: event_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(event_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/#{encode_id(event_id)}",
      params: Params.event_mutation_params(params),
      json: Params.event_update_body(params)
    )
    |> Response.handle_event_response(params)
  end

  @doc "Calls the Google Calendar `delete_event` operation with `calendar_id`, `event_id`."
  @spec delete_event(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_event(%{calendar_id: calendar_id, event_id: event_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(event_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/#{encode_id(event_id)}",
      params: Params.delete_event_params(params)
    )
    |> Response.handle_event_delete_response(params)
  end

  @doc "Calls the Google Calendar `move_event` operation with `calendar_id`, `event_id`."
  @spec move_event(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def move_event(%{calendar_id: calendar_id, event_id: event_id} = params, access_token)
      when is_binary(calendar_id) and is_binary(event_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v3/calendars/#{encode_id(calendar_id)}/events/#{encode_id(event_id)}/move",
      params: Params.event_move_params(params)
    )
    |> Response.handle_event_response(
      Map.put(params, :calendar_id, Params.destination_calendar_id(params))
    )
  end

  defp encode_id(id), do: URI.encode(id, &URI.char_unreserved?/1)
end
