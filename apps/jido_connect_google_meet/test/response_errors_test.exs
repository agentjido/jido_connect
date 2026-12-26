defmodule Jido.Connect.Google.Meet.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Meet.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_space_response,
        :handle_conference_record_list_response,
        :handle_conference_record_response,
        :handle_participant_list_response,
        :handle_participant_response,
        :handle_recording_list_response,
        :handle_recording_response,
        :handle_transcript_list_response,
        :handle_transcript_response,
        :handle_transcript_entry_list_response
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
