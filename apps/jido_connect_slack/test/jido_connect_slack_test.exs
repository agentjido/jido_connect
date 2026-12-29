defmodule Jido.Connect.SlackTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Slack
  alias Jido.Connect

  test "Slack integration declares first actions" do
    spec = Slack.integration()

    assert spec.id == :slack
    assert spec.package == :jido_connect_slack
    assert spec.tags == [:chat, :collaboration, :messaging]
    assert [%{id: :workspace_access}] = spec.policies

    assert {:ok,
            %{
              id: "slack.channel.list",
              resource: :channel,
              verb: :list,
              policies: [:workspace_access],
              mutation?: false
            }} =
             Connect.action(spec, "slack.channel.list")

    assert {:ok,
            %{
              id: "slack.thread.replies",
              resource: :thread,
              verb: :read,
              policies: [:workspace_access],
              scopes: ["channels:history"],
              auth_profile: :bot,
              auth_profiles: [:bot, :user],
              mutation?: false
            }} =
             Connect.action(spec, "slack.thread.replies")

    assert {:ok,
            %{
              id: "slack.conversation.info",
              resource: :conversation,
              verb: :read,
              policies: [:workspace_access],
              scopes: ["channels:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.conversation.info")

    assert {:ok,
            %{
              id: "slack.channel.create",
              resource: :channel,
              verb: :create,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.channel.create")

    assert {:ok,
            %{
              id: "slack.channel.archive",
              resource: :channel,
              verb: :archive,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :always,
              risk: :destructive
            }} =
             Connect.action(spec, "slack.channel.archive")

    assert {:ok,
            %{
              id: "slack.channel.unarchive",
              resource: :channel,
              verb: :unarchive,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.channel.unarchive")

    assert {:ok,
            %{
              id: "slack.channel.rename",
              resource: :channel,
              verb: :update,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.channel.rename")

    assert {:ok,
            %{
              id: "slack.conversation.invite",
              resource: :conversation_member,
              verb: :create,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.conversation.invite")

    assert {:ok,
            %{
              id: "slack.conversation.kick",
              resource: :conversation_member,
              verb: :delete,
              policies: [:workspace_access],
              scopes: ["channels:manage"],
              mutation?: true,
              confirmation: :always,
              risk: :destructive
            }} =
             Connect.action(spec, "slack.conversation.kick")

    assert {:ok,
            %{
              id: "slack.conversation.open",
              resource: :conversation,
              verb: :create,
              policies: [:workspace_access],
              scopes: ["im:write"],
              mutation?: true
            }} =
             Connect.action(spec, "slack.conversation.open")

    assert {:ok,
            %{
              id: "slack.conversation.members",
              resource: :conversation_member,
              verb: :list,
              policies: [:workspace_access],
              scopes: ["channels:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.conversation.members")

    assert {:ok,
            %{
              id: "slack.message.post",
              auth_profile: :bot,
              auth_profiles: [:bot, :user],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.message.post")

    assert {:ok,
            %{
              id: "slack.message.search",
              resource: :message,
              verb: :search,
              policies: [:workspace_access],
              scopes: ["search:read"],
              auth_profile: :user,
              auth_profiles: [:user],
              mutation?: false
            }} =
             Connect.action(spec, "slack.message.search")

    assert {:ok,
            %{
              id: "slack.message.post_ephemeral",
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.message.post_ephemeral")

    assert {:ok,
            %{
              id: "slack.message.schedule",
              resource: :message,
              verb: :create,
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.message.schedule")

    assert {:ok,
            %{
              id: "slack.message.unschedule",
              resource: :message,
              verb: :cancel,
              mutation?: true,
              confirmation: :always,
              risk: :destructive
            }} =
             Connect.action(spec, "slack.message.unschedule")

    assert {:ok, %{id: "slack.message.update", mutation?: true, confirmation: :required_for_ai}} =
             Connect.action(spec, "slack.message.update")

    assert {:ok,
            %{
              id: "slack.message.delete",
              mutation?: true,
              confirmation: :always,
              risk: :destructive,
              auth_profile: :bot,
              auth_profiles: [:bot, :user]
            }} =
             Connect.action(spec, "slack.message.delete")

    assert {:ok,
            %{
              id: "slack.reaction.list",
              resource: :reaction,
              verb: :list,
              policies: [:workspace_access],
              scopes: ["reactions:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.reaction.list")

    assert {:ok,
            %{
              id: "slack.reaction.add",
              resource: :reaction,
              verb: :create,
              policies: [:workspace_access],
              scopes: ["reactions:write"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.reaction.add")

    assert {:ok,
            %{
              id: "slack.reaction.remove",
              resource: :reaction,
              verb: :delete,
              policies: [:workspace_access],
              scopes: ["reactions:write"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.reaction.remove")

    assert {:ok,
            %{
              id: "slack.pin.list",
              resource: :pin,
              verb: :list,
              policies: [:workspace_access],
              scopes: ["pins:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.pin.list")

    assert {:ok,
            %{
              id: "slack.pin.add",
              resource: :pin,
              verb: :create,
              policies: [:workspace_access],
              scopes: ["pins:write"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.pin.add")

    assert {:ok,
            %{
              id: "slack.pin.remove",
              resource: :pin,
              verb: :delete,
              policies: [:workspace_access],
              scopes: ["pins:write"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.pin.remove")

    assert {:ok,
            %{
              id: "slack.file.search",
              resource: :file,
              verb: :search,
              policies: [:workspace_access],
              scopes: ["search:read"],
              auth_profile: :user,
              auth_profiles: [:user],
              mutation?: false
            }} =
             Connect.action(spec, "slack.file.search")

    assert {:ok,
            %{
              id: "slack.file.share",
              resource: :file,
              verb: :share,
              policies: [:workspace_access],
              scopes: ["files:write"],
              mutation?: true,
              confirmation: :required_for_ai
            }} =
             Connect.action(spec, "slack.file.share")

    assert {:ok,
            %{
              id: "slack.auth.test",
              resource: :auth,
              verb: :read,
              policies: [:workspace_access],
              auth_profile: :bot,
              auth_profiles: [:bot, :user],
              mutation?: false
            }} =
             Connect.action(spec, "slack.auth.test")

    assert {:ok,
            %{
              id: "slack.team.info",
              resource: :team,
              verb: :read,
              policies: [:workspace_access],
              scopes: ["team:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.team.info")

    assert {:ok,
            %{
              id: "slack.user.list",
              resource: :user,
              verb: :list,
              policies: [:workspace_access],
              scopes: ["users:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.user.list")

    assert {:ok,
            %{
              id: "slack.user.info",
              resource: :user,
              verb: :read,
              policies: [:workspace_access],
              scopes: ["users:read"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.user.info")

    assert {:ok,
            %{
              id: "slack.user.lookup_by_email",
              resource: :user,
              verb: :read,
              policies: [:workspace_access],
              scopes: ["users:read.email"],
              mutation?: false
            }} =
             Connect.action(spec, "slack.user.lookup_by_email")

    assert {:ok,
            %{
              id: "slack.event.app_mention",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["app_mentions:read"],
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.app_mention")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :text,
             :ts,
             :thread_ts
           ]

    assert {:ok,
            %{
              id: "slack.event.message.channels",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["channels:history"],
              dedupe: %{key: [:team_id, :channel, :ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.message.channels")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :text,
             :ts,
             :thread_ts,
             :event_ts,
             :subtype,
             :file_ids,
             :view,
             :viewer
           ]

    assert {:ok,
            %{
              id: "slack.event.message.groups",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["groups:history"],
              dedupe: %{key: [:team_id, :channel, :ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.message.groups")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :text,
             :ts,
             :thread_ts,
             :event_ts,
             :subtype,
             :file_ids,
             :view,
             :viewer
           ]

    assert {:ok,
            %{
              id: "slack.event.message.im",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["im:history"],
              dedupe: %{key: [:team_id, :channel, :ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.message.im")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :user_team,
             :source_team,
             :text,
             :ts,
             :thread_ts,
             :event_ts,
             :sender,
             :conversation,
             :subtype,
             :file_ids,
             :shared_messages,
             :view,
             :viewer
           ]

    assert {:ok,
            %{
              id: "slack.event.message.mpim",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["mpim:history"],
              dedupe: %{key: [:team_id, :channel, :ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.message.mpim")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :user_team,
             :source_team,
             :text,
             :ts,
             :thread_ts,
             :event_ts,
             :sender,
             :conversation,
             :subtype,
             :file_ids,
             :shared_messages,
             :view,
             :viewer
           ]

    assert {:ok,
            %{
              id: "slack.event.message.thread_reply",
              kind: :webhook,
              resource: :message,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["channels:history", "groups:history", "im:history", "mpim:history"],
              dedupe: %{key: [:team_id, :channel, :thread_ts, :ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.message.thread_reply")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :channel,
             :channel_type,
             :user,
             :user_team,
             :source_team,
             :text,
             :ts,
             :thread_ts,
             :event_ts,
             :sender,
             :conversation,
             :subtype,
             :file_ids,
             :shared_messages,
             :view,
             :viewer
           ]

    for family <- ["channels", "groups", "im", "mpim", "thread_reply"] do
      assert {:ok, trigger} = Connect.trigger(spec, "slack.event.message.#{family}")
      assert %{enum: ["bot", "user"]} = Enum.find(trigger.signal, &(&1.name == :view))
    end

    assert {:ok,
            %{
              id: "slack.event.reaction_added",
              kind: :webhook,
              resource: :reaction,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["reactions:read"],
              dedupe: %{key: [:team_id, :user, :reaction, :item_type, :channel, :ts, :event_ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.reaction_added")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :user,
             :reaction,
             :item_user,
             :item,
             :item_type,
             :channel,
             :ts,
             :file,
             :file_comment,
             :event_ts,
             :actor,
             :item_owner
           ]

    assert {:ok,
            %{
              id: "slack.event.reaction_removed",
              kind: :webhook,
              resource: :reaction,
              verb: :watch,
              policies: [:workspace_access],
              scopes: ["reactions:read"],
              dedupe: %{key: [:team_id, :user, :reaction, :item_type, :channel, :ts, :event_ts]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.reaction_removed")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :user,
             :reaction,
             :item_user,
             :item,
             :item_type,
             :channel,
             :ts,
             :file,
             :file_comment,
             :event_ts,
             :actor,
             :item_owner
           ]

    assert {:ok,
            %{
              id: "slack.event.app_uninstalled",
              kind: :webhook,
              resource: :app,
              verb: :watch,
              policies: [:workspace_access],
              scopes: [],
              dedupe: %{key: [:team_id, :api_app_id, :event_id]},
              verification: %{
                kind: :slack_signed_request,
                signature_header: "x-slack-signature",
                timestamp_header: "x-slack-request-timestamp"
              }
            } = trigger} = Connect.trigger(spec, "slack.event.app_uninstalled")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :api_app_id,
             :event_time,
             :authorizations
           ]

    assert {:ok,
            %{
              id: "slack.event.tokens_revoked",
              kind: :webhook,
              resource: :token,
              verb: :watch,
              policies: [:workspace_access],
              scopes: [],
              dedupe: %{key: [:team_id, :api_app_id, :event_id]}
            } = trigger} = Connect.trigger(spec, "slack.event.tokens_revoked")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :api_app_id,
             :event_time,
             :tokens,
             :oauth_user_ids,
             :bot_user_ids
           ]

    assert {:ok,
            %{
              id: "slack.event.scope_denied",
              kind: :webhook,
              resource: :scope,
              verb: :watch,
              policies: [:workspace_access],
              scopes: [],
              dedupe: %{key: [:team_id, :api_app_id, :event_id]}
            } = trigger} = Connect.trigger(spec, "slack.event.scope_denied")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :api_app_id,
             :event_time,
             :scope,
             :scopes,
             :user,
             :trigger_id,
             :event_ts
           ]

    assert {:ok,
            %{
              id: "slack.event.app_home_opened",
              kind: :webhook,
              resource: :app_home,
              verb: :watch,
              policies: [:workspace_access],
              scopes: [],
              dedupe: %{key: [:team_id, :user, :channel, :event_ts]}
            } = trigger} = Connect.trigger(spec, "slack.event.app_home_opened")

    assert Enum.map(trigger.signal, & &1.name) == [
             :team_id,
             :event_id,
             :api_app_id,
             :user,
             :channel,
             :tab,
             :view,
             :event_ts,
             :actor,
             :conversation
           ]
  end

  test "message change triggers declare one history scope, event dedupe and their signal" do
    spec = Slack.integration()

    rows = [
      {"channels", "channels:history", "channel"},
      {"groups", "groups:history", "group"},
      {"im", "im:history", "im"},
      {"mpim", "mpim:history", "mpim"}
    ]

    identity = [:team_id, :event_id, :channel, :channel_type, :subtype, :ts, :thread_ts]
    authors = [:user, :bot_id, :app_id]
    timestamps = [:notification_ts, :event_ts]
    view = [:view, :viewer]

    for {family, scope, _channel_type} <- rows,
        {action, subtype, fields} <- [
          {"changed", "message_changed",
           identity ++ authors ++ [:editor, :edited_ts, :text] ++ timestamps ++ view},
          {"deleted", "message_deleted", identity ++ authors ++ timestamps ++ view}
        ] do
      id = "slack.event.message.#{family}.#{action}"

      assert {:ok,
              %{
                kind: :webhook,
                resource: :message,
                verb: :watch,
                data_classification: :workspace_content,
                auth_profile: :bot,
                policies: [:workspace_access],
                scopes: [^scope],
                dedupe: %{key: [:team_id, :event_id]},
                verification: %{
                  kind: :slack_signed_request,
                  signature_header: "x-slack-signature",
                  timestamp_header: "x-slack-request-timestamp"
                }
              } = trigger} = Connect.trigger(spec, id)

      assert Enum.map(trigger.signal, & &1.name) == fields, id

      required = for field <- trigger.signal, field.required?, do: field.name
      assert required == [:team_id, :event_id, :channel, :subtype, :ts], id

      assert %{enum: [^subtype]} = Enum.find(trigger.signal, &(&1.name == :subtype))
      assert %{enum: ["bot", "user"]} = Enum.find(trigger.signal, &(&1.name == :view))
    end

    # The bot's default grants stay without the private history scopes.
    assert %{
             default_scopes: [
               "channels:read",
               "channels:manage",
               "channels:history",
               "groups:write",
               "im:write",
               "mpim:write",
               "app_mentions:read",
               "chat:write",
               "files:write",
               "pins:read",
               "pins:write",
               "reactions:read",
               "reactions:write",
               "team:read",
               "users:read"
             ]
           } = Enum.find(spec.auth_profiles, &(&1.id == :bot))
  end

  test "Slack catalog entry exposes setup, auth, and runtime capabilities" do
    entry = Connect.Catalog.entry(Jido.Connect.Slack)
    features = entry.capabilities |> Enum.map(& &1.feature) |> MapSet.new()

    assert entry.package == :jido_connect_slack
    assert MapSet.member?(features, :oauth2)
    assert MapSet.member?(features, :generated_jido_actions)
    assert MapSet.member?(features, :slack_app_manifest)
    assert MapSet.member?(features, :signed_request_verification)
  end

  test "Slack integration compiles generated Jido modules" do
    assert Application.get_env(:jido_connect_slack, :jido_connect_providers) == [
             Jido.Connect.Slack
           ]

    assert Slack.jido_action_modules() == [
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

    assert Slack.jido_sensor_modules() == [
             Jido.Connect.Slack.Sensors.AppMention,
             Jido.Connect.Slack.Sensors.PublicChannelMessage,
             Jido.Connect.Slack.Sensors.PrivateChannelMessage,
             Jido.Connect.Slack.Sensors.DirectMessage,
             Jido.Connect.Slack.Sensors.MultiPersonDirectMessage,
             Jido.Connect.Slack.Sensors.ThreadReply,
             Jido.Connect.Slack.Sensors.PublicChannelMessageChanged,
             Jido.Connect.Slack.Sensors.PublicChannelMessageDeleted,
             Jido.Connect.Slack.Sensors.PrivateChannelMessageChanged,
             Jido.Connect.Slack.Sensors.PrivateChannelMessageDeleted,
             Jido.Connect.Slack.Sensors.DirectMessageChanged,
             Jido.Connect.Slack.Sensors.DirectMessageDeleted,
             Jido.Connect.Slack.Sensors.MultiPersonDirectMessageChanged,
             Jido.Connect.Slack.Sensors.MultiPersonDirectMessageDeleted,
             Jido.Connect.Slack.Sensors.ReactionAdded,
             Jido.Connect.Slack.Sensors.ReactionRemoved,
             Jido.Connect.Slack.Sensors.ChannelCreated,
             Jido.Connect.Slack.Sensors.ChannelRename,
             Jido.Connect.Slack.Sensors.ChannelArchive,
             Jido.Connect.Slack.Sensors.ChannelUnarchive,
             Jido.Connect.Slack.Sensors.MemberJoinedChannel,
             Jido.Connect.Slack.Sensors.MemberLeftChannel,
             Jido.Connect.Slack.Sensors.FileCreated,
             Jido.Connect.Slack.Sensors.FileShared,
             Jido.Connect.Slack.Sensors.FilePublic,
             Jido.Connect.Slack.Sensors.FileDeleted,
             Jido.Connect.Slack.Sensors.FileChange,
             Jido.Connect.Slack.Sensors.AppUninstalled,
             Jido.Connect.Slack.Sensors.TokensRevoked,
             Jido.Connect.Slack.Sensors.ScopeDenied,
             Jido.Connect.Slack.Sensors.AppHomeOpened,
             Jido.Connect.Slack.Sensors.BlockActions
           ]

    assert Slack.jido_plugin_module() == Slack.Plugin

    assert %Connect.Catalog.Manifest{
             id: :slack,
             package: :jido_connect_slack,
             generated_modules: %{
               actions: [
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
               ],
               sensors: [
                 Jido.Connect.Slack.Sensors.AppMention,
                 Jido.Connect.Slack.Sensors.PublicChannelMessage,
                 Jido.Connect.Slack.Sensors.PrivateChannelMessage,
                 Jido.Connect.Slack.Sensors.DirectMessage,
                 Jido.Connect.Slack.Sensors.MultiPersonDirectMessage,
                 Jido.Connect.Slack.Sensors.ThreadReply,
                 Jido.Connect.Slack.Sensors.PublicChannelMessageChanged,
                 Jido.Connect.Slack.Sensors.PublicChannelMessageDeleted,
                 Jido.Connect.Slack.Sensors.PrivateChannelMessageChanged,
                 Jido.Connect.Slack.Sensors.PrivateChannelMessageDeleted,
                 Jido.Connect.Slack.Sensors.DirectMessageChanged,
                 Jido.Connect.Slack.Sensors.DirectMessageDeleted,
                 Jido.Connect.Slack.Sensors.MultiPersonDirectMessageChanged,
                 Jido.Connect.Slack.Sensors.MultiPersonDirectMessageDeleted,
                 Jido.Connect.Slack.Sensors.ReactionAdded,
                 Jido.Connect.Slack.Sensors.ReactionRemoved,
                 Jido.Connect.Slack.Sensors.ChannelCreated,
                 Jido.Connect.Slack.Sensors.ChannelRename,
                 Jido.Connect.Slack.Sensors.ChannelArchive,
                 Jido.Connect.Slack.Sensors.ChannelUnarchive,
                 Jido.Connect.Slack.Sensors.MemberJoinedChannel,
                 Jido.Connect.Slack.Sensors.MemberLeftChannel,
                 Jido.Connect.Slack.Sensors.FileCreated,
                 Jido.Connect.Slack.Sensors.FileShared,
                 Jido.Connect.Slack.Sensors.FilePublic,
                 Jido.Connect.Slack.Sensors.FileDeleted,
                 Jido.Connect.Slack.Sensors.FileChange,
                 Jido.Connect.Slack.Sensors.AppUninstalled,
                 Jido.Connect.Slack.Sensors.TokensRevoked,
                 Jido.Connect.Slack.Sensors.ScopeDenied,
                 Jido.Connect.Slack.Sensors.AppHomeOpened,
                 Jido.Connect.Slack.Sensors.BlockActions
               ],
               plugin: Jido.Connect.Slack.Plugin
             }
           } = Slack.jido_connect_manifest()

    assert {:module, Jido.Connect.Slack.Actions.ListChannels} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ListChannels)

    assert {:module, Jido.Connect.Slack.Actions.GetThreadReplies} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.GetThreadReplies)

    assert {:module, Jido.Connect.Slack.Actions.CreateChannel} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.CreateChannel)

    assert {:module, Jido.Connect.Slack.Actions.ArchiveChannel} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ArchiveChannel)

    assert {:module, Jido.Connect.Slack.Actions.UnarchiveChannel} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.UnarchiveChannel)

    assert {:module, Jido.Connect.Slack.Actions.RenameChannel} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.RenameChannel)

    assert {:module, Jido.Connect.Slack.Actions.KickUser} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.KickUser)

    assert {:module, Jido.Connect.Slack.Actions.SearchMessages} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.SearchMessages)

    assert {:module, Jido.Connect.Slack.Actions.ListConversationMembers} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ListConversationMembers)

    assert {:module, Jido.Connect.Slack.Actions.SearchFiles} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.SearchFiles)

    assert {:module, Jido.Connect.Slack.Actions.UploadFile} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.UploadFile)

    assert {:module, Jido.Connect.Slack.Actions.ShareFile} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ShareFile)

    assert {:module, Jido.Connect.Slack.Actions.AuthTest} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.AuthTest)

    assert {:module, Jido.Connect.Slack.Actions.TeamInfo} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.TeamInfo)

    assert {:module, Jido.Connect.Slack.Actions.ListUsers} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ListUsers)

    assert {:module, Jido.Connect.Slack.Actions.UserInfo} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.UserInfo)

    assert {:module, Jido.Connect.Slack.Actions.LookupUserByEmail} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.LookupUserByEmail)

    assert {:module, Jido.Connect.Slack.Actions.UpdateMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.UpdateMessage)

    assert {:module, Jido.Connect.Slack.Actions.PostEphemeral} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.PostEphemeral)

    assert {:module, Jido.Connect.Slack.Actions.ScheduleMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ScheduleMessage)

    assert {:module, Jido.Connect.Slack.Actions.UnscheduleMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.UnscheduleMessage)

    assert {:module, Jido.Connect.Slack.Actions.DeleteMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.DeleteMessage)

    assert {:module, Jido.Connect.Slack.Actions.AddPin} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.AddPin)

    assert {:module, Jido.Connect.Slack.Actions.RemovePin} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.RemovePin)

    assert {:module, Jido.Connect.Slack.Actions.ListReactions} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.ListReactions)

    assert {:module, Jido.Connect.Slack.Actions.AddReaction} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.AddReaction)

    assert {:module, Jido.Connect.Slack.Actions.RemoveReaction} =
             Code.ensure_loaded(Jido.Connect.Slack.Actions.RemoveReaction)

    assert {:module, Jido.Connect.Slack.Plugin} =
             Code.ensure_loaded(Jido.Connect.Slack.Plugin)

    assert {:module, Jido.Connect.Slack.Sensors.AppMention} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.AppMention)

    assert {:module, Jido.Connect.Slack.Sensors.PublicChannelMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.PublicChannelMessage)

    assert {:module, Jido.Connect.Slack.Sensors.PrivateChannelMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.PrivateChannelMessage)

    assert {:module, Jido.Connect.Slack.Sensors.DirectMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.DirectMessage)

    assert {:module, Jido.Connect.Slack.Sensors.MultiPersonDirectMessage} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.MultiPersonDirectMessage)

    assert {:module, Jido.Connect.Slack.Sensors.ThreadReply} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.ThreadReply)

    assert {:module, Jido.Connect.Slack.Sensors.ReactionAdded} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.ReactionAdded)

    assert {:module, Jido.Connect.Slack.Sensors.ReactionRemoved} =
             Code.ensure_loaded(Jido.Connect.Slack.Sensors.ReactionRemoved)

    assert function_exported?(Jido.Connect.Slack.Actions.ListChannels, :run, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.AppMention, :handle_event, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.PublicChannelMessage, :handle_event, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.PrivateChannelMessage, :handle_event, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.DirectMessage, :handle_event, 2)

    assert function_exported?(
             Jido.Connect.Slack.Sensors.MultiPersonDirectMessage,
             :handle_event,
             2
           )

    assert function_exported?(Jido.Connect.Slack.Sensors.ThreadReply, :handle_event, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.ReactionAdded, :handle_event, 2)
    assert function_exported?(Jido.Connect.Slack.Sensors.ReactionRemoved, :handle_event, 2)

    assert function_exported?(Jido.Connect.Slack.Plugin, :plugin_spec, 1)
  end
end
