defmodule Jido.Connect.Slack.ClientFailuresTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Slack.Client.Response

  for {handler, arity} <- [
        handle_channel_list_response: 1,
        handle_thread_replies_response: 2,
        handle_conversation_history_response: 2,
        handle_search_messages_response: 1,
        handle_search_files_response: 1,
        handle_conversation_info_response: 2,
        handle_create_channel_response: 1,
        handle_archive_conversation_response: 2,
        handle_unarchive_conversation_response: 2,
        handle_rename_conversation_response: 1,
        handle_invite_conversation_response: 2,
        handle_kick_conversation_response: 2,
        handle_open_conversation_response: 1,
        handle_conversation_members_response: 2,
        handle_message_response: 1,
        handle_ephemeral_message_response: 2,
        handle_scheduled_message_response: 1,
        handle_delete_scheduled_message_response: 2,
        handle_delete_message_response: 1,
        handle_delete_file_response: 2,
        handle_add_reaction_response: 2,
        handle_remove_reaction_response: 2,
        handle_get_reactions_response: 2,
        handle_pin_list_response: 2,
        handle_add_pin_response: 2,
        handle_remove_pin_response: 2,
        handle_upload_url_response: 1,
        handle_file_content_response: 1,
        handle_complete_upload_response: 2,
        handle_share_file_response: 2,
        handle_user_list_response: 1,
        handle_user_info_response: 1,
        handle_lookup_user_by_email_response: 1,
        handle_map_response: 1,
        handle_team_info_response: 1
      ] do
    test "#{handler} propagates a network failure" do
      args = if unquote(arity) == 1, do: [], else: [%{}]

      assert {:error, %ProviderError{}} =
               apply(Response, unquote(handler), [{:error, :timeout} | args])
    end
  end

  for {handler, arity} <- [
        handle_thread_replies_response: 2,
        handle_search_messages_response: 1,
        handle_search_files_response: 1,
        handle_conversation_info_response: 2,
        handle_create_channel_response: 1,
        handle_rename_conversation_response: 1,
        handle_invite_conversation_response: 2,
        handle_open_conversation_response: 1,
        handle_conversation_members_response: 2,
        handle_ephemeral_message_response: 2,
        handle_scheduled_message_response: 1,
        handle_pin_list_response: 2,
        handle_upload_url_response: 1,
        handle_complete_upload_response: 2,
        handle_user_info_response: 1,
        handle_lookup_user_by_email_response: 1,
        handle_team_info_response: 1
      ] do
    test "#{handler} rejects malformed result data" do
      args = if unquote(arity) == 1, do: [], else: [%{}]

      response =
        {:ok,
         %{
           status: 200,
           body: %{
             "ok" => true,
             "files" => false,
             "items" => false,
             "members" => false,
             "messages" => false
           }
         }}

      assert {:error, %ProviderError{}} = apply(Response, unquote(handler), [response | args])
    end
  end
end
