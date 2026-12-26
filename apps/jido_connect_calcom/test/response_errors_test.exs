defmodule Jido.Connect.Calcom.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Calcom.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_event_types_response,
        :handle_list_bookings_response,
        :handle_get_booking_response,
        :handle_cancel_booking_response,
        :handle_reschedule_booking_response,
        :handle_create_webhook_response,
        :handle_list_webhooks_response,
        :handle_delete_webhook_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: :malformed}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end
end
