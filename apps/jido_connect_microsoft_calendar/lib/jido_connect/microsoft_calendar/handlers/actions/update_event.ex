defmodule Jido.Connect.MicrosoftCalendar.Handlers.Actions.UpdateEvent do
  @moduledoc false

  alias Jido.Connect.Microsoft.Transport
  alias Jido.Connect.MicrosoftCalendar.Handlers.Actions.EventBody
  alias Jido.Connect.MicrosoftCalendar.Normalizer

  @doc """
  Updates an existing Microsoft Calendar event via Microsoft Graph.

  PATCH /me/events/{event_id} or PATCH /me/calendars/{calendar_id}/events/{event_id}
  with a JSON body containing only the fields to update.
  """
  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: %{access_token: access_token}})
      when is_binary(access_token) do
    case Map.get(input, :event_id) do
      nil ->
        {:error, :event_id_required}

      event_id ->
        body = EventBody.update(input)
        request = Transport.request(access_token)
        url = event_url(Map.get(input, :calendar_id), event_id)

        case Transport.request(request, :patch, url: url, json: body) do
          {:ok, %{status: 200, body: response_body}} when is_map(response_body) ->
            normalize(response_body)

          {:ok, response} ->
            Transport.handle_error_response({:ok, response},
              message: "Failed to update Microsoft calendar event"
            )

          {:error, _reason} = error ->
            Transport.handle_error_response(error,
              message: "Failed to update Microsoft calendar event"
            )
        end
    end
  end

  def run(_input, _context), do: {:error, :missing_access_token}

  defp event_url(nil, event_id), do: "/me/events/#{event_id}"
  defp event_url(calendar_id, event_id), do: "/me/calendars/#{calendar_id}/events/#{event_id}"

  defp normalize(response_body) do
    case Normalizer.event(response_body) do
      {:ok, event} -> {:ok, %{event: event}}
      {:error, _reason} = error -> error
    end
  end
end
