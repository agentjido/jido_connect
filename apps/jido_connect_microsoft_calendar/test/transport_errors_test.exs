defmodule Jido.Connect.MicrosoftCalendar.TransportErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.MicrosoftCalendar.Handlers.Actions

  setup {Req.Test, :verify_on_exit!}

  @runtime %{credentials: %{access_token: "fixture"}}

  for handler <- [
        Actions.AcceptEvent,
        Actions.CancelEvent,
        Actions.CreateEvent,
        Actions.DeclineEvent,
        Actions.DeleteEvent,
        Actions.FindMeetingTimes,
        Actions.GetCalendar,
        Actions.GetEvent,
        Actions.GetSchedule,
        Actions.ListCalendars,
        Actions.ListEvents,
        Actions.TentativelyAcceptEvent,
        Actions.UpdateEvent
      ] do
    test "#{inspect(handler)} reports a transport timeout" do
      Req.Test.expect(:microsoft_graph, &Req.Test.transport_error(&1, :timeout))

      input = %{
        event_id: "evt",
        calendar_id: "cal",
        schedules: ["user@example.test"],
        start_date_time: "2026-01-01T09:00:00",
        end_date_time: "2026-01-01T10:00:00"
      }

      assert {:error, %ProviderError{provider: :microsoft}} =
               unquote(handler).run(input, @runtime)
    end
  end
end
