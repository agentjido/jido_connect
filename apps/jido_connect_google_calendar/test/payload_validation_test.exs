defmodule Jido.Connect.Google.Calendar.PayloadValidationTest do
  use ExUnit.Case, async: true
  alias Jido.Connect.Google.Calendar.Availability
  alias Jido.Connect.Google.Calendar.Client.Response
  alias Jido.Connect.Google.Calendar.FreeBusy

  alias Jido.Connect.Google.Calendar.Handlers.Actions.{
    ChannelLifecycle,
    EventMutation,
    FreeBusyRequest
  }

  @times %{time_min: "2026-01-03T08:00:00Z", time_max: "2026-01-03T12:00:00Z"}
  @channel %{
    channel_id: "id",
    address: "https://example.org",
    ttl_seconds: 60,
    expiration_ms: 1200
  }

  test "checks channel identity, endpoint and expiry" do
    assert :ok = ChannelLifecycle.validate_watch_input(@channel, [])

    for {field, value} <- [
          channel_id: " ",
          channel_id: nil,
          address: "http://example.org",
          channel_type: "unknown",
          channel_type: 42,
          ttl_seconds: -1,
          expiration_ms: -5
        ] do
      assert {:error, _} =
               ChannelLifecycle.validate_watch_input(Map.put(@channel, field, value), [])
    end

    assert {:error, _} = ChannelLifecycle.validate_watch_input(@channel, [:calendar_id])
    assert {:error, _} = ChannelLifecycle.validate_stop_input(@channel)
  end

  test "validates event times and optional fields" do
    for data <- [
          %{},
          %{start: "today"},
          %{start: 42, end: 50},
          %{start: 42, end: 50, all_day: true},
          %{start: "invalid", end: "bad"}
        ] do
      assert {:error, _} = EventMutation.validate_create(data)
    end

    for {key, value} <- [
          start: "today",
          attendees: "bad",
          attendees: [42],
          attendees: [%{email: " "}],
          attendees: [%{email: "a@b.org", response_status: "invalid"}],
          attendees: [%{email: "a@b.org", additional_guests: -1}],
          recurrence: "bad",
          recurrence: [42],
          send_updates: "bad"
        ] do
      assert {:error, _} = EventMutation.validate_update(%{key => value})
    end

    assert :ok =
             EventMutation.validate_update(%{
               attendees: [%{email: "a@b.org", additional_guests: 0}]
             })
  end

  test "rejects invalid availability bounds and busy intervals" do
    free = FreeBusy.new!(@times)
    assert {:error, _} = Availability.candidate_windows(nil, @times)

    for {key, value} <- [
          time_min: 42,
          time_max: "invalid",
          time_max: @times.time_min,
          duration_minutes: 0,
          slot_step_minutes: -5,
          max_windows: 0
        ] do
      assert {:error, _} = Availability.candidate_windows(free, Map.put(@times, key, value))
    end

    assert {:error, _} =
             Availability.candidate_windows(%{free | busy: [%{start: "invalid"}]}, @times)

    busy = [
      %{start: @times.time_min, end: "2026-01-03T09:00:00Z"},
      %{start: @times.time_min, end: "2026-01-03T10:00:00Z"}
    ]

    assert {:ok, [_, _]} =
             Availability.candidate_windows(
               %{free | busy: busy},
               Map.merge(@times, %{duration_minutes: 60.0, slot_step_minutes: 60})
             )
  end

  test "rejects malformed freebusy requests and malformed event and ACL responses" do
    for {field, value} <- [
          calendar_ids: [],
          calendar_ids: [" "],
          calendar_ids: nil,
          time_min: "bad",
          time_max: @times.time_min,
          group_expansion_max: 101,
          calendar_expansion_max: 51
        ] do
      input = @times |> Map.put(:calendar_ids, ["primary"]) |> Map.put(field, value)
      assert {:error, _} = FreeBusyRequest.validate(input)
    end

    response = {:ok, %{status: 200, body: :bad}}
    assert {:error, _} = Response.handle_acl_list_response(response, %{})
    assert {:error, _} = Response.handle_acl_rule_response(response, %{})
    assert {:error, _} = Response.handle_event_list_response(response, %{})
    assert {:error, _} = Response.handle_event_response(response, %{})

    assert {:error, _} =
             Response.handle_event_list_response(
               {:ok, %{status: 200, body: %{"items" => 42}}},
               %{}
             )
  end
end
