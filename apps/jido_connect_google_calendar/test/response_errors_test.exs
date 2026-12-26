defmodule Jido.Connect.Google.Calendar.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.Calendar.Client.Response

  for handler <- [
        :handle_calendar_list_response,
        :handle_calendar_response,
        :handle_channel_response,
        :handle_free_busy_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: :malformed}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end

  for handler <- [
        :handle_calendar_delete_response,
        :handle_calendar_clear_response,
        :handle_calendar_list_delete_response,
        :handle_event_list_response,
        :handle_event_response,
        :handle_event_delete_response,
        :handle_channel_stop_response,
        :handle_acl_list_response,
        :handle_acl_rule_response,
        :handle_acl_delete_response
      ] do
    test "#{handler} propagates a timeout when request parameters are present" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout}, %{})
    end
  end
end
