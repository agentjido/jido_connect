defmodule Jido.Connect.Google.Drive.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.Drive.Client.Response

  for handler <- [
        :handle_file_list_response,
        :handle_file_response,
        :handle_about_response,
        :handle_permission_list_response,
        :handle_permission_response,
        :handle_revision_list_response,
        :handle_revision_response,
        :handle_comment_list_response,
        :handle_comment_response,
        :handle_reply_list_response,
        :handle_reply_response,
        :handle_shared_drive_list_response,
        :handle_shared_drive_response,
        :handle_start_page_token_response,
        :handle_change_list_response,
        :handle_channel_response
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
        :handle_file_content_response,
        :handle_file_delete_response,
        :handle_permission_delete_response,
        :handle_revision_delete_response,
        :handle_comment_delete_response,
        :handle_reply_delete_response,
        :handle_shared_drive_delete_response,
        :handle_channel_stop_response
      ] do
    test "#{handler} propagates a timeout when request parameters are present" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout}, %{})
    end
  end
end
