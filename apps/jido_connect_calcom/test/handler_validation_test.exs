defmodule Jido.Connect.Calcom.HandlerValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Calcom.Handlers.Actions

  def cancel_booking(params, _token), do: {:ok, params}
  def create_webhook(params, _token), do: {:ok, params}
  def reschedule_booking(params, _token), do: {:ok, params}

  test "rejects missing identifiers and required fields" do
    ctx = %{credentials: %{}}
    assert {:error, %{reason: :invalid_webhook_id}} = Actions.DeleteWebhook.run(%{}, ctx)
    assert {:error, %{reason: :invalid_booking_uid}} = Actions.CancelBooking.run(%{}, ctx)
    assert {:error, %{reason: :invalid_booking_uid}} = Actions.RescheduleBooking.run(%{}, ctx)
    assert {:error, %{reason: :invalid_booking_uid}} = Actions.GetBooking.run(%{}, ctx)

    assert {:error, %{reason: :invalid_reschedule_start}} =
             Actions.RescheduleBooking.run(%{booking_uid: "abc"}, ctx)

    assert {:error, %{reason: :invalid_subscriber_url}} = Actions.CreateWebhook.run(%{}, ctx)

    assert {:error, %{reason: :invalid_triggers}} =
             Actions.CreateWebhook.run(%{subscriber_url: "https://example.org"}, ctx)
  end

  test "passes optional webhook and booking fields to the client" do
    ctx = %{credentials: %{calcom_client: __MODULE__}}

    webhook = %{
      subscriber_url: "https://example.org",
      triggers: ["BOOKING_CREATED"],
      active: false,
      payload_template: "{}",
      event_type_id: 1
    }

    assert {:ok, %{webhook: ^webhook}} = Actions.CreateWebhook.run(webhook, ctx)

    cancel = %{
      booking_uid: " abc ",
      cancellation_reason: "busy",
      cancel_subsequent_bookings: false,
      seat_uid: "s"
    }

    assert {:ok,
            %{
              booking: %{
                booking_uid: "abc",
                body: %{
                  "seatUid" => "s",
                  "cancelSubsequentBookings" => false,
                  "cancellationReason" => "busy"
                }
              }
            }} = Actions.CancelBooking.run(cancel, ctx)
  end
end
