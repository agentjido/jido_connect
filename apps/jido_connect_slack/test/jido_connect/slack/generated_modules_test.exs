defmodule Jido.Connect.Slack.GeneratedModulesTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Slack.TestSupport.ActionRuntime

  alias Jido.Connect.Slack
  alias Jido.Connect.Slack.Actions

  test "generated action metadata tracks the DSL action" do
    projection = Actions.PostMessage.jido_connect_projection()

    assert projection.action_id == "slack.message.post"
    assert projection.label == "Post message"
    assert projection.resource == :message
    assert projection.verb == :create
    assert projection.policies == [:workspace_access]

    assert Enum.map(projection.input, & &1.name) == [
             :channel,
             :text,
             :thread_ts,
             :reply_broadcast,
             :blocks
           ]

    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert Actions.PostMessage.name() == "slack_message_post"

    search_projection = Actions.SearchMessages.jido_connect_projection()

    assert search_projection.action_id == "slack.message.search"
    assert search_projection.label == "Search messages"
    assert search_projection.resource == :message
    assert search_projection.verb == :search
    assert search_projection.scopes == ["search:read"]
    assert search_projection.auth_profiles == [:user]

    assert Enum.map(search_projection.input, & &1.name) == [
             :query,
             :in,
             :from,
             :before,
             :after,
             :on,
             :has,
             :sort,
             :sort_dir,
             :count,
             :page,
             :cursor,
             :highlight,
             :team_id
           ]

    assert Enum.map(search_projection.output, & &1.name) == [
             :query,
             :messages,
             :total_count,
             :pagination,
             :paging,
             :next_cursor
           ]

    assert search_projection.risk == :read
    assert search_projection.confirmation == :none
    assert Actions.SearchMessages.name() == "slack_message_search"

    search_files_projection = Actions.SearchFiles.jido_connect_projection()

    assert search_files_projection.action_id == "slack.file.search"
    assert search_files_projection.label == "Search files"
    assert search_files_projection.resource == :file
    assert search_files_projection.verb == :search
    assert search_files_projection.scopes == ["search:read"]
    assert search_files_projection.auth_profiles == [:user]

    assert Enum.map(search_files_projection.input, & &1.name) == [
             :query,
             :in,
             :from,
             :before,
             :after,
             :on,
             :has,
             :sort,
             :sort_dir,
             :count,
             :page,
             :cursor,
             :highlight,
             :team_id
           ]

    assert Enum.map(search_files_projection.output, & &1.name) == [
             :query,
             :files,
             :total_count,
             :pagination,
             :paging,
             :next_cursor
           ]

    assert search_files_projection.risk == :read
    assert search_files_projection.confirmation == :none
    assert Actions.SearchFiles.name() == "slack_file_search"

    ephemeral_projection = Actions.PostEphemeral.jido_connect_projection()

    assert ephemeral_projection.action_id == "slack.message.post_ephemeral"
    assert ephemeral_projection.label == "Post ephemeral message"
    assert ephemeral_projection.resource == :message
    assert ephemeral_projection.verb == :create
    assert ephemeral_projection.scopes == ["chat:write"]

    assert Enum.map(ephemeral_projection.input, & &1.name) == [
             :channel,
             :user,
             :text,
             :thread_ts,
             :blocks
           ]

    assert Enum.map(ephemeral_projection.output, & &1.name) == [
             :channel,
             :user,
             :message_ts
           ]

    assert ephemeral_projection.risk == :write
    assert ephemeral_projection.confirmation == :required_for_ai
    assert Actions.PostEphemeral.name() == "slack_message_post_ephemeral"

    schedule_projection = Actions.ScheduleMessage.jido_connect_projection()

    assert schedule_projection.action_id == "slack.message.schedule"
    assert schedule_projection.label == "Schedule message"
    assert schedule_projection.resource == :message
    assert schedule_projection.verb == :create
    assert schedule_projection.scopes == ["chat:write"]

    assert Enum.map(schedule_projection.input, & &1.name) == [
             :channel,
             :text,
             :post_at,
             :thread_ts,
             :reply_broadcast,
             :blocks
           ]

    assert Enum.map(schedule_projection.output, & &1.name) == [
             :channel,
             :scheduled_message_id,
             :post_at,
             :message
           ]

    assert schedule_projection.risk == :write
    assert schedule_projection.confirmation == :required_for_ai
    assert Actions.ScheduleMessage.name() == "slack_message_schedule"

    unschedule_projection = Actions.UnscheduleMessage.jido_connect_projection()

    assert unschedule_projection.action_id == "slack.message.unschedule"
    assert unschedule_projection.label == "Unschedule message"
    assert unschedule_projection.resource == :message
    assert unschedule_projection.verb == :cancel
    assert unschedule_projection.scopes == ["chat:write"]

    assert Enum.map(unschedule_projection.input, & &1.name) == [
             :channel,
             :scheduled_message_id
           ]

    assert Enum.map(unschedule_projection.output, & &1.name) == [
             :channel,
             :scheduled_message_id
           ]

    assert unschedule_projection.risk == :destructive
    assert unschedule_projection.confirmation == :always
    assert Actions.UnscheduleMessage.name() == "slack_message_unschedule"

    update_projection = Actions.UpdateMessage.jido_connect_projection()

    assert update_projection.action_id == "slack.message.update"
    assert update_projection.label == "Update message"
    assert update_projection.resource == :message
    assert update_projection.verb == :update

    assert Enum.map(update_projection.input, & &1.name) == [
             :channel,
             :ts,
             :text,
             :blocks
           ]

    assert update_projection.risk == :write
    assert update_projection.confirmation == :required_for_ai
    assert Actions.UpdateMessage.name() == "slack_message_update"

    delete_projection = Actions.DeleteMessage.jido_connect_projection()

    assert delete_projection.action_id == "slack.message.delete"
    assert delete_projection.label == "Delete message"
    assert delete_projection.resource == :message
    assert delete_projection.verb == :delete

    assert Enum.map(delete_projection.input, & &1.name) == [
             :channel,
             :ts
           ]

    assert Enum.map(delete_projection.output, & &1.name) == [
             :channel,
             :ts
           ]

    assert delete_projection.risk == :destructive
    assert delete_projection.confirmation == :always
    assert delete_projection.auth_profile == :bot
    assert delete_projection.auth_profiles == [:bot, :user]
    assert Actions.DeleteMessage.name() == "slack_message_delete"

    list_reactions_projection = Actions.ListReactions.jido_connect_projection()

    assert list_reactions_projection.action_id == "slack.reaction.list"
    assert list_reactions_projection.label == "List reactions"
    assert list_reactions_projection.resource == :reaction
    assert list_reactions_projection.verb == :list
    assert list_reactions_projection.scopes == ["reactions:read"]

    assert Enum.map(list_reactions_projection.input, & &1.name) == [
             :channel,
             :timestamp,
             :file,
             :file_comment,
             :full
           ]

    assert Enum.map(list_reactions_projection.output, & &1.name) == [
             :type,
             :channel,
             :timestamp,
             :file_id,
             :file_comment_id,
             :message,
             :file,
             :file_comment,
             :reactions
           ]

    assert list_reactions_projection.risk == :read
    assert list_reactions_projection.confirmation == :none
    assert Actions.ListReactions.name() == "slack_reaction_list"

    reaction_projection = Actions.AddReaction.jido_connect_projection()

    assert reaction_projection.action_id == "slack.reaction.add"
    assert reaction_projection.label == "Add reaction"
    assert reaction_projection.resource == :reaction
    assert reaction_projection.verb == :create
    assert reaction_projection.scopes == ["reactions:write"]

    assert Enum.map(reaction_projection.input, & &1.name) == [
             :channel,
             :timestamp,
             :name
           ]

    assert Enum.map(reaction_projection.output, & &1.name) == [
             :channel,
             :timestamp,
             :name
           ]

    assert reaction_projection.risk == :write
    assert reaction_projection.confirmation == :required_for_ai
    assert Actions.AddReaction.name() == "slack_reaction_add"

    remove_reaction_projection =
      Actions.RemoveReaction.jido_connect_projection()

    assert remove_reaction_projection.action_id == "slack.reaction.remove"
    assert remove_reaction_projection.label == "Remove reaction"
    assert remove_reaction_projection.resource == :reaction
    assert remove_reaction_projection.verb == :delete
    assert remove_reaction_projection.scopes == ["reactions:write"]

    assert Enum.map(remove_reaction_projection.input, & &1.name) == [
             :channel,
             :timestamp,
             :name
           ]

    assert Enum.map(remove_reaction_projection.output, & &1.name) == [
             :channel,
             :timestamp,
             :name
           ]

    assert remove_reaction_projection.risk == :write
    assert remove_reaction_projection.confirmation == :required_for_ai
    assert Actions.RemoveReaction.name() == "slack_reaction_remove"

    list_pins_projection = Actions.ListPins.jido_connect_projection()

    assert list_pins_projection.action_id == "slack.pin.list"
    assert list_pins_projection.label == "List pinned items"
    assert list_pins_projection.resource == :pin
    assert list_pins_projection.verb == :list
    assert list_pins_projection.scopes == ["pins:read"]

    assert Enum.map(list_pins_projection.input, & &1.name) == [
             :channel
           ]

    assert Enum.map(list_pins_projection.output, & &1.name) == [
             :channel,
             :items
           ]

    assert list_pins_projection.risk == :read
    assert list_pins_projection.confirmation == :none
    assert Actions.ListPins.name() == "slack_pin_list"

    pin_projection = Actions.AddPin.jido_connect_projection()

    assert pin_projection.action_id == "slack.pin.add"
    assert pin_projection.label == "Pin message"
    assert pin_projection.resource == :pin
    assert pin_projection.verb == :create
    assert pin_projection.scopes == ["pins:write"]

    assert Enum.map(pin_projection.input, & &1.name) == [
             :channel,
             :timestamp
           ]

    assert Enum.map(pin_projection.output, & &1.name) == [
             :type,
             :channel,
             :timestamp
           ]

    assert pin_projection.risk == :write
    assert pin_projection.confirmation == :required_for_ai
    assert Actions.AddPin.name() == "slack_pin_add"

    remove_pin_projection = Actions.RemovePin.jido_connect_projection()

    assert remove_pin_projection.action_id == "slack.pin.remove"
    assert remove_pin_projection.label == "Unpin message"
    assert remove_pin_projection.resource == :pin
    assert remove_pin_projection.verb == :delete
    assert remove_pin_projection.scopes == ["pins:write"]

    assert Enum.map(remove_pin_projection.input, & &1.name) == [
             :channel,
             :timestamp
           ]

    assert Enum.map(remove_pin_projection.output, & &1.name) == [
             :type,
             :channel,
             :timestamp
           ]

    assert remove_pin_projection.risk == :write
    assert remove_pin_projection.confirmation == :required_for_ai
    assert Actions.RemovePin.name() == "slack_pin_remove"

    upload_projection = Actions.UploadFile.jido_connect_projection()

    assert upload_projection.action_id == "slack.file.upload"
    assert upload_projection.label == "Upload file"
    assert upload_projection.resource == :file
    assert upload_projection.verb == :upload
    assert upload_projection.scopes == ["files:write"]

    assert Enum.map(upload_projection.input, & &1.name) == [
             :channel_id,
             :filename,
             :content,
             :title,
             :initial_comment,
             :thread_ts,
             :alt_txt,
             :snippet_type
           ]

    assert Enum.map(upload_projection.output, & &1.name) == [
             :file_id,
             :files
           ]

    assert upload_projection.risk == :write
    assert upload_projection.confirmation == :required_for_ai
    assert Actions.UploadFile.name() == "slack_file_upload"

    share_projection = Actions.ShareFile.jido_connect_projection()

    assert share_projection.action_id == "slack.file.share"
    assert share_projection.label == "Share file"
    assert share_projection.resource == :file
    assert share_projection.verb == :share
    assert share_projection.scopes == ["files:write"]

    assert Enum.map(share_projection.input, & &1.name) == [
             :file_id,
             :channels,
             :title,
             :initial_comment,
             :thread_ts
           ]

    assert Enum.map(share_projection.output, & &1.name) == [
             :file_id,
             :files
           ]

    assert share_projection.risk == :write
    assert share_projection.confirmation == :required_for_ai
    assert Actions.ShareFile.name() == "slack_file_share"

    delete_file_projection = Actions.DeleteFile.jido_connect_projection()

    assert delete_file_projection.action_id == "slack.file.delete"
    assert delete_file_projection.label == "Delete file"
    assert delete_file_projection.resource == :file
    assert delete_file_projection.verb == :delete
    assert delete_file_projection.scopes == ["files:write"]

    assert Enum.map(delete_file_projection.input, & &1.name) == [
             :file_id
           ]

    assert Enum.map(delete_file_projection.output, & &1.name) == [
             :file_id
           ]

    assert delete_file_projection.risk == :destructive
    assert delete_file_projection.confirmation == :always
    assert Actions.DeleteFile.name() == "slack_file_delete"

    list_projection = Actions.ListChannels.jido_connect_projection()
    assert list_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    replies_projection = Actions.GetThreadReplies.jido_connect_projection()
    assert replies_projection.action_id == "slack.thread.replies"
    assert replies_projection.resource == :thread
    assert replies_projection.verb == :read
    assert replies_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(replies_projection.input, & &1.name) == [
             :channel,
             :ts,
             :conversation_type,
             :limit,
             :cursor,
             :oldest,
             :latest,
             :inclusive
           ]

    assert Enum.map(replies_projection.output, & &1.name) == [
             :channel,
             :thread_ts,
             :messages,
             :reply_count,
             :latest_reply,
             :next_cursor,
             :has_more
           ]

    members_projection =
      Actions.ListConversationMembers.jido_connect_projection()

    assert members_projection.action_id == "slack.conversation.members"
    assert members_projection.resource == :conversation_member
    assert members_projection.verb == :list
    assert members_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(members_projection.input, & &1.name) == [
             :channel,
             :conversation_type,
             :limit,
             :cursor
           ]

    assert Enum.map(members_projection.output, & &1.name) == [
             :channel,
             :members,
             :next_cursor
           ]

    conversation_info_projection =
      Actions.GetConversationInfo.jido_connect_projection()

    assert conversation_info_projection.action_id == "slack.conversation.info"
    assert conversation_info_projection.resource == :conversation
    assert conversation_info_projection.verb == :read
    assert conversation_info_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(conversation_info_projection.input, & &1.name) == [
             :channel,
             :conversation_type,
             :include_locale
           ]

    assert Enum.map(conversation_info_projection.output, & &1.name) == [
             :channel,
             :conversation
           ]

    create_channel_projection =
      Actions.CreateChannel.jido_connect_projection()

    assert create_channel_projection.action_id == "slack.channel.create"
    assert create_channel_projection.resource == :channel
    assert create_channel_projection.verb == :create
    assert create_channel_projection.scopes == ["channels:manage"]
    assert create_channel_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(create_channel_projection.input, & &1.name) == [
             :name,
             :is_private,
             :team_id
           ]

    assert Enum.map(create_channel_projection.output, & &1.name) == [
             :channel
           ]

    archive_channel_projection =
      Actions.ArchiveChannel.jido_connect_projection()

    assert archive_channel_projection.action_id == "slack.channel.archive"
    assert archive_channel_projection.label == "Archive channel"
    assert archive_channel_projection.resource == :channel
    assert archive_channel_projection.verb == :archive
    assert archive_channel_projection.scopes == ["channels:manage"]
    assert archive_channel_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(archive_channel_projection.input, & &1.name) == [
             :channel,
             :conversation_type
           ]

    assert Enum.map(archive_channel_projection.output, & &1.name) == [
             :channel
           ]

    assert archive_channel_projection.risk == :destructive
    assert archive_channel_projection.confirmation == :always
    assert Actions.ArchiveChannel.name() == "slack_channel_archive"

    unarchive_channel_projection =
      Actions.UnarchiveChannel.jido_connect_projection()

    assert unarchive_channel_projection.action_id == "slack.channel.unarchive"
    assert unarchive_channel_projection.label == "Unarchive channel"
    assert unarchive_channel_projection.resource == :channel
    assert unarchive_channel_projection.verb == :unarchive
    assert unarchive_channel_projection.scopes == ["channels:manage"]
    assert unarchive_channel_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(unarchive_channel_projection.input, & &1.name) == [
             :channel,
             :conversation_type
           ]

    assert Enum.map(unarchive_channel_projection.output, & &1.name) == [
             :channel
           ]

    assert unarchive_channel_projection.risk == :write
    assert unarchive_channel_projection.confirmation == :required_for_ai
    assert Actions.UnarchiveChannel.name() == "slack_channel_unarchive"

    rename_channel_projection =
      Actions.RenameChannel.jido_connect_projection()

    assert rename_channel_projection.action_id == "slack.channel.rename"
    assert rename_channel_projection.label == "Rename channel"
    assert rename_channel_projection.resource == :channel
    assert rename_channel_projection.verb == :update
    assert rename_channel_projection.scopes == ["channels:manage"]
    assert rename_channel_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(rename_channel_projection.input, & &1.name) == [
             :channel,
             :name,
             :conversation_type
           ]

    assert Enum.map(rename_channel_projection.output, & &1.name) == [
             :channel
           ]

    assert rename_channel_projection.risk == :write
    assert rename_channel_projection.confirmation == :required_for_ai
    assert Actions.RenameChannel.name() == "slack_channel_rename"

    invite_users_projection =
      Actions.InviteUsers.jido_connect_projection()

    assert invite_users_projection.action_id == "slack.conversation.invite"
    assert invite_users_projection.label == "Invite users to channel"
    assert invite_users_projection.resource == :conversation_member
    assert invite_users_projection.verb == :create
    assert invite_users_projection.scopes == ["channels:manage"]
    assert invite_users_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(invite_users_projection.input, & &1.name) == [
             :channel,
             :users,
             :force,
             :conversation_type
           ]

    assert Enum.map(invite_users_projection.output, & &1.name) == [
             :channel,
             :invited_users,
             :failed_users,
             :partial_failure
           ]

    assert invite_users_projection.risk == :write
    assert invite_users_projection.confirmation == :required_for_ai
    assert Actions.InviteUsers.name() == "slack_conversation_invite"

    kick_user_projection =
      Actions.KickUser.jido_connect_projection()

    assert kick_user_projection.action_id == "slack.conversation.kick"
    assert kick_user_projection.label == "Remove user from channel"
    assert kick_user_projection.resource == :conversation_member
    assert kick_user_projection.verb == :delete
    assert kick_user_projection.scopes == ["channels:manage"]
    assert kick_user_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(kick_user_projection.input, & &1.name) == [
             :channel,
             :user,
             :conversation_type
           ]

    assert Enum.map(kick_user_projection.output, & &1.name) == [
             :channel,
             :user
           ]

    assert kick_user_projection.risk == :destructive
    assert kick_user_projection.confirmation == :always
    assert Actions.KickUser.name() == "slack_conversation_kick"

    open_conversation_projection =
      Actions.OpenConversation.jido_connect_projection()

    assert open_conversation_projection.action_id == "slack.conversation.open"
    assert open_conversation_projection.resource == :conversation
    assert open_conversation_projection.verb == :create
    assert open_conversation_projection.scopes == ["im:write"]
    assert open_conversation_projection.scope_resolver == Jido.Connect.Slack.ScopeResolver

    assert Enum.map(open_conversation_projection.input, & &1.name) == [
             :users,
             :channel,
             :conversation_type,
             :return_im,
             :prevent_creation
           ]

    assert Enum.map(open_conversation_projection.output, & &1.name) == [
             :channel,
             :conversation
           ]

    auth_projection = Actions.AuthTest.jido_connect_projection()
    assert auth_projection.action_id == "slack.auth.test"
    assert auth_projection.resource == :auth
    assert auth_projection.verb == :read

    team_projection = Actions.TeamInfo.jido_connect_projection()
    assert team_projection.action_id == "slack.team.info"

    assert Enum.map(team_projection.output, & &1.name) == [
             :team_id,
             :name,
             :domain,
             :email_domain,
             :enterprise_id,
             :enterprise_name,
             :team
           ]

    user_projection = Actions.ListUsers.jido_connect_projection()
    assert user_projection.action_id == "slack.user.list"
    assert user_projection.resource == :user
    assert user_projection.verb == :list

    assert Enum.map(user_projection.input, & &1.name) == [
             :limit,
             :cursor,
             :team_id,
             :include_locale
           ]

    assert Enum.map(user_projection.output, & &1.name) == [:users, :next_cursor]

    user_info_projection = Actions.UserInfo.jido_connect_projection()
    assert user_info_projection.action_id == "slack.user.info"
    assert user_info_projection.resource == :user
    assert user_info_projection.verb == :read

    assert Enum.map(user_info_projection.input, & &1.name) == [
             :user,
             :include_locale
           ]

    assert Enum.map(user_info_projection.output, & &1.name) == [
             :user_id,
             :team_id,
             :name,
             :real_name,
             :tz,
             :deleted,
             :is_bot,
             :is_app_user,
             :user_type,
             :bot_id,
             :updated,
             :profile,
             :user
           ]

    lookup_user_projection =
      Actions.LookupUserByEmail.jido_connect_projection()

    assert lookup_user_projection.action_id == "slack.user.lookup_by_email"
    assert lookup_user_projection.resource == :user
    assert lookup_user_projection.verb == :read
    assert lookup_user_projection.scopes == ["users:read.email"]

    assert Enum.map(lookup_user_projection.input, & &1.name) == [
             :email
           ]

    assert Enum.map(lookup_user_projection.output, & &1.name) == [
             :user_id,
             :team_id,
             :name,
             :real_name,
             :tz,
             :deleted,
             :is_bot,
             :is_app_user,
             :user_type,
             :bot_id,
             :updated,
             :profile,
             :user
           ]
  end

  test "generated plugin filters actions and reports availability" do
    spec = Slack.Plugin.plugin_spec(%{})

    assert spec.actions == [
             Jido.Connect.Slack.Actions.ListChannels,
             Jido.Connect.Slack.Actions.GetThreadReplies,
             Jido.Connect.Slack.Actions.GetConversationHistory,
             Jido.Connect.Slack.Actions.GetConversationInfo,
             Jido.Connect.Slack.Actions.CreateChannel,
             Jido.Connect.Slack.Actions.ArchiveChannel,
             Jido.Connect.Slack.Actions.UnarchiveChannel,
             Jido.Connect.Slack.Actions.RenameChannel,
             Jido.Connect.Slack.Actions.InviteUsers,
             Jido.Connect.Slack.Actions.KickUser,
             Jido.Connect.Slack.Actions.OpenConversation,
             Jido.Connect.Slack.Actions.ListConversationMembers,
             Jido.Connect.Slack.Actions.SearchFiles,
             Jido.Connect.Slack.Actions.UploadFile,
             Jido.Connect.Slack.Actions.ShareFile,
             Jido.Connect.Slack.Actions.DeleteFile,
             Jido.Connect.Slack.Actions.AuthTest,
             Jido.Connect.Slack.Actions.TeamInfo,
             Jido.Connect.Slack.Actions.PostMessage,
             Jido.Connect.Slack.Actions.SearchMessages,
             Jido.Connect.Slack.Actions.PostEphemeral,
             Jido.Connect.Slack.Actions.ScheduleMessage,
             Jido.Connect.Slack.Actions.UnscheduleMessage,
             Jido.Connect.Slack.Actions.UpdateMessage,
             Jido.Connect.Slack.Actions.DeleteMessage,
             Jido.Connect.Slack.Actions.ListPins,
             Jido.Connect.Slack.Actions.AddPin,
             Jido.Connect.Slack.Actions.RemovePin,
             Jido.Connect.Slack.Actions.GetPresence,
             Jido.Connect.Slack.Actions.SetPresence,
             Jido.Connect.Slack.Actions.SetStatus,
             Jido.Connect.Slack.Actions.ClearStatus,
             Jido.Connect.Slack.Actions.ListEmoji,
             Jido.Connect.Slack.Actions.ListUnreadMessages,
             Jido.Connect.Slack.Actions.MarkConversationRead,
             Jido.Connect.Slack.Actions.ListReactions,
             Jido.Connect.Slack.Actions.AddReaction,
             Jido.Connect.Slack.Actions.RemoveReaction,
             Jido.Connect.Slack.Actions.ListUsers,
             Jido.Connect.Slack.Actions.UserInfo,
             Jido.Connect.Slack.Actions.LookupUserByEmail
           ]

    filtered =
      Slack.Plugin.plugin_spec(%{
        allowed_actions: ["slack.channel.list"]
      })

    assert filtered.actions == [Jido.Connect.Slack.Actions.ListChannels]

    [list_available | _] =
      Slack.Plugin.tool_availability(%{
        connection: elem(context_and_lease(), 0).connection
      })

    assert list_available.state == :available

    [missing_scopes | _] =
      Slack.Plugin.tool_availability(%{
        connection: %{elem(context_and_lease(), 0).connection | scopes: []}
      })

    assert missing_scopes.state == :missing_scopes
    assert missing_scopes.missing_scopes == ["channels:read"]
  end

  test "generated app mention sensor exposes trigger metadata and metadata-only runtime mode" do
    assert_metadata_only_sensor(Jido.Connect.Slack.Sensors.AppMention, "slack.event.app_mention")
  end

  test "generated private channel message sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.PrivateChannelMessage,
      "slack.event.message.groups"
    )
  end

  test "generated direct message sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.DirectMessage,
      "slack.event.message.im"
    )
  end

  test "generated multi-person direct message sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.MultiPersonDirectMessage,
      "slack.event.message.mpim"
    )
  end

  test "generated thread reply sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.ThreadReply,
      "slack.event.message.thread_reply"
    )
  end

  test "generated message change sensors expose metadata-only runtime mode" do
    sensors = [
      {Jido.Connect.Slack.Sensors.PublicChannelMessageChanged,
       "slack.event.message.channels.changed"},
      {Jido.Connect.Slack.Sensors.PublicChannelMessageDeleted,
       "slack.event.message.channels.deleted"},
      {Jido.Connect.Slack.Sensors.PrivateChannelMessageChanged,
       "slack.event.message.groups.changed"},
      {Jido.Connect.Slack.Sensors.PrivateChannelMessageDeleted,
       "slack.event.message.groups.deleted"},
      {Jido.Connect.Slack.Sensors.DirectMessageChanged, "slack.event.message.im.changed"},
      {Jido.Connect.Slack.Sensors.DirectMessageDeleted, "slack.event.message.im.deleted"},
      {Jido.Connect.Slack.Sensors.MultiPersonDirectMessageChanged,
       "slack.event.message.mpim.changed"},
      {Jido.Connect.Slack.Sensors.MultiPersonDirectMessageDeleted,
       "slack.event.message.mpim.deleted"}
    ]

    for {sensor, trigger_id} <- sensors do
      assert_metadata_only_sensor(sensor, trigger_id)
    end
  end

  test "generated reaction added sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.ReactionAdded,
      "slack.event.reaction_added"
    )
  end

  test "generated reaction removed sensor exposes metadata-only runtime mode" do
    assert_metadata_only_sensor(
      Jido.Connect.Slack.Sensors.ReactionRemoved,
      "slack.event.reaction_removed"
    )
  end

  test "generated channel lifecycle sensors expose metadata-only runtime mode" do
    sensors = [
      {Jido.Connect.Slack.Sensors.ChannelCreated, "slack.event.channel_created"},
      {Jido.Connect.Slack.Sensors.ChannelRename, "slack.event.channel_rename"},
      {Jido.Connect.Slack.Sensors.ChannelArchive, "slack.event.channel_archive"},
      {Jido.Connect.Slack.Sensors.ChannelUnarchive, "slack.event.channel_unarchive"},
      {Jido.Connect.Slack.Sensors.MemberJoinedChannel, "slack.event.member_joined_channel"},
      {Jido.Connect.Slack.Sensors.MemberLeftChannel, "slack.event.member_left_channel"},
      {Jido.Connect.Slack.Sensors.AppUninstalled, "slack.event.app_uninstalled"},
      {Jido.Connect.Slack.Sensors.TokensRevoked, "slack.event.tokens_revoked"},
      {Jido.Connect.Slack.Sensors.ScopeDenied, "slack.event.scope_denied"},
      {Jido.Connect.Slack.Sensors.AppHomeOpened, "slack.event.app_home_opened"}
    ]

    for {sensor, trigger_id} <- sensors do
      assert_metadata_only_sensor(sensor, trigger_id)
    end
  end
end
