defmodule Jido.Connect.Google.Calendar.Handlers.Actions.UpdateCalendar do
  @moduledoc false

  alias Jido.Connect.Google.Calendar.Handlers.Actions.{CalendarResource, ResourceHelpers}

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with :ok <- CalendarResource.validate_required(input, [:calendar_id, :summary]),
         {:ok, client} <- ResourceHelpers.fetch_client(credentials),
         {:ok, calendar} <-
           client.update_calendar(
             CalendarResource.normalize_input(input),
             Map.get(credentials, :access_token)
           ) do
      {:ok, %{calendar: ResourceHelpers.public_map(calendar)}}
    end
  end
end
