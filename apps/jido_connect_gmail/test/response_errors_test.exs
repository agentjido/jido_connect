defmodule Jido.Connect.Gmail.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Gmail.Client.Response

  for handler <- [
        :handle_profile_response,
        :handle_label_list_response,
        :handle_draft_list_response,
        :handle_label_response,
        :handle_message_list_response,
        :handle_message_response,
        :handle_thread_list_response,
        :handle_thread_response,
        :handle_history_list_response,
        :handle_watch_response,
        :handle_attachment_response,
        :handle_draft_response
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
