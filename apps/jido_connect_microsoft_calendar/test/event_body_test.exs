defmodule Jido.Connect.MicrosoftCalendar.EventBodyTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MicrosoftCalendar.Handlers.Actions.EventBody

  test "a patch distinguishes missing fields from explicit false and empty attendees" do
    assert EventBody.update(%{}) == %{}

    assert EventBody.update(%{attendees: [], is_all_day: false}) == %{
             "attendees" => [],
             "isAllDay" => false
           }

    refute Map.has_key?(EventBody.create(%{attendees: []}), "attendees")
  end

  test "patches preserve the requested time zone and content type" do
    assert EventBody.update(%{
             start_date_time: "2026-02-02T12:00:00",
             time_zone: "Central Standard Time",
             location: "Room A",
             body: "<p>Agenda</p>",
             content_type: "html"
           }) == %{
             "start" => %{
               "dateTime" => "2026-02-02T12:00:00",
               "timeZone" => "Central Standard Time"
             },
             "location" => %{"displayName" => "Room A"},
             "body" => %{"content" => "<p>Agenda</p>", "contentType" => "html"}
           }
  end

  test "the create request preserves optional attendees and expands bare addresses" do
    guest = %{"emailAddress" => %{"address" => "guest@example.test"}, "type" => "optional"}
    required = %{"emailAddress" => %{"address" => "owner@example.test"}, "type" => "required"}

    assert %{"attendees" => [^guest, ^required]} =
             EventBody.create(%{attendees: [guest, %{address: "owner@example.test"}]})
  end
end
