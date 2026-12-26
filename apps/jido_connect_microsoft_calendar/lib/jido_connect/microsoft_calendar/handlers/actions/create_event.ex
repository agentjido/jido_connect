defmodule Jido.Connect.MicrosoftCalendar.Handlers.Actions.CreateEvent do
  @moduledoc false

  alias Jido.Connect.Microsoft.Transport
  alias Jido.Connect.MicrosoftCalendar.Handlers.Actions.EventBody
  alias Jido.Connect.MicrosoftCalendar.Normalizer

  @doc """
  Creates a new event in a Microsoft Calendar via Microsoft Graph.

  POST /me/calendar/events or POST /me/calendars/{calendar_id}/events
  with a JSON body containing subject, body, start/end times, location,
  and attendees.
  """
  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: %{access_token: access_token}})
      when is_binary(access_token) do
    body = EventBody.create(input)
    request = Transport.request(access_token)
    url = events_url(Map.get(input, :calendar_id))

    case Transport.request(request, :post, url: url, json: body) do
      {:ok, %{status: 201, body: response_body}} when is_map(response_body) ->
        normalize_event(response_body)

      {:ok, %{status: 200, body: response_body}} when is_map(response_body) ->
        normalize_event(response_body)

      {:ok, response} ->
        Transport.handle_error_response({:ok, response},
          message: "Failed to create Microsoft calendar event"
        )

      {:error, _reason} = error ->
        Transport.handle_error_response(error,
          message: "Failed to create Microsoft calendar event"
        )
    end
  end

  def run(_input, _context), do: {:error, :missing_access_token}

  defp events_url(nil), do: "/me/calendar/events"
  defp events_url(calendar_id), do: "/me/calendars/#{calendar_id}/events"

  defp normalize_event(response_body) do
    case Normalizer.event(response_body) do
      {:ok, event} -> {:ok, %{event: event}}
      {:error, _reason} = error -> error
    end
  end
end
