defmodule Jido.Connect.Slack.ConversationActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Slack.TestSupport.ActionRuntime

  alias Jido.Connect.Slack.Actions
  alias Jido.Connect

  test "generated list channels action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channels: [%{id: "C123", name: "general"}], next_cursor: ""}} =
             Actions.ListChannels.run(
               %{types: "public_channel"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "list channels resolves scopes from requested conversation types" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["groups:read"]}} =
             Actions.ListChannels.run(
               %{types: "private_channel"},
               %{integration_context: context, credential_lease: lease}
             )

    private_context = %{
      context
      | connection: %{
          context.connection
          | scopes: ["channels:read", "groups:read", "chat:write"]
        }
    }

    assert {:ok, %{channels: [%{id: "G123", name: "private"}], next_cursor: ""}} =
             Actions.ListChannels.run(
               %{types: "private_channel"},
               %{integration_context: private_context, credential_lease: lease}
             )
  end

  test "generated list conversation members action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: "C123", members: ["U123", "U456"], next_cursor: "next"}} =
             Actions.ListConversationMembers.run(
               %{channel: "C123", limit: 100},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "list conversation members resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:read"]
            }} =
             Actions.ListConversationMembers.run(
               %{channel: "G123"},
               %{integration_context: context, credential_lease: lease}
             )

    private_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes ++ ["groups:read"]
        }
    }

    assert {:ok, %{channel: "G123", members: ["U789"]}} =
             Actions.ListConversationMembers.run(
               %{channel: "G123"},
               %{integration_context: private_context, credential_lease: lease}
             )
  end

  test "generated get conversation info action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              conversation: %{
                "id" => "C123",
                "name" => "general",
                "is_channel" => true
              }
            }} =
             Actions.GetConversationInfo.run(
               %{channel: "C123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "get conversation info resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:read"]
            }} =
             Actions.GetConversationInfo.run(
               %{channel: "G123"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["im:read"]
            }} =
             Actions.GetConversationInfo.run(
               %{channel: "D123"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["mpim:read"]
            }} =
             Actions.GetConversationInfo.run(
               %{channel: "CMP123", conversation_type: "mpim"},
               %{integration_context: context, credential_lease: lease}
             )

    expanded_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes ++ ["groups:read", "im:read", "mpim:read"]
        }
    }

    assert {:ok, %{channel: "G123", conversation: %{"is_private" => true}}} =
             Actions.GetConversationInfo.run(
               %{channel: "G123"},
               %{integration_context: expanded_context, credential_lease: lease}
             )

    assert {:ok, %{channel: "D123", conversation: %{"is_im" => true}}} =
             Actions.GetConversationInfo.run(
               %{channel: "D123"},
               %{integration_context: expanded_context, credential_lease: lease}
             )

    assert {:ok, %{channel: "CMP123", conversation: %{"is_mpim" => true}}} =
             Actions.GetConversationInfo.run(
               %{channel: "CMP123", conversation_type: "mpim"},
               %{integration_context: expanded_context, credential_lease: lease}
             )
  end

  test "generated create channel action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: %{
                id: "C999",
                name: "project-updates",
                is_private: false
              }
            }} =
             Actions.CreateChannel.run(
               %{name: "project-updates", is_private: false},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "create channel resolves scopes for public and private channels" do
    {context, lease} = context_and_lease()

    no_manage_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["channels:manage", "groups:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["channels:manage"]
            }} =
             Actions.CreateChannel.run(
               %{name: "project-updates", is_private: false},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.CreateChannel.run(
               %{name: "secret-updates", is_private: true},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:ok, %{channel: %{id: "G999", is_private: true}}} =
             Actions.CreateChannel.run(
               %{name: "secret-updates", is_private: true},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated archive channel action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: "C999"}} =
             Actions.ArchiveChannel.run(
               %{channel: "C999"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "archive channel resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    no_manage_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["channels:manage", "groups:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["channels:manage"]
            }} =
             Actions.ArchiveChannel.run(
               %{channel: "C999"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.ArchiveChannel.run(
               %{channel: "G999"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.ArchiveChannel.run(
               %{channel: "G999", conversation_type: "public_channel"},
               %{
                 integration_context: context,
                 credential_lease: %{lease | scopes: ["channels:manage"]}
               }
             )

    assert {:ok, %{channel: "G999"}} =
             Actions.ArchiveChannel.run(
               %{channel: "G999"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated unarchive channel action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: "C999"}} =
             Actions.UnarchiveChannel.run(
               %{channel: "C999"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "unarchive channel resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    no_manage_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["channels:manage", "groups:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["channels:manage"]
            }} =
             Actions.UnarchiveChannel.run(
               %{channel: "C999"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.UnarchiveChannel.run(
               %{channel: "G999"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:ok, %{channel: "G999"}} =
             Actions.UnarchiveChannel.run(
               %{channel: "G999"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated rename channel action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: %{id: "C999", name: "renamed-channel"}}} =
             Actions.RenameChannel.run(
               %{channel: "C999", name: "renamed-channel"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "rename channel resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    no_manage_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["channels:manage", "groups:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["channels:manage"]
            }} =
             Actions.RenameChannel.run(
               %{channel: "C999", name: "renamed-channel"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.RenameChannel.run(
               %{channel: "G999", name: "renamed-private"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:ok, %{channel: %{id: "G999", name: "renamed-private"}}} =
             Actions.RenameChannel.run(
               %{channel: "G999", name: "renamed-private"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "create channel validates Slack channel names" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :name}
            }} =
             Actions.CreateChannel.run(
               %{name: "Invalid Name", is_private: false},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "rename channel validates Slack channel names" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :name}
            }} =
             Actions.RenameChannel.run(
               %{channel: "C999", name: "Invalid Name"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated invite users action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: %{
                id: "C999",
                name: "project-updates",
                is_archived: false,
                is_private: false,
                is_member: true
              },
              invited_users: ["U123", "U456"],
              failed_users: [],
              partial_failure: false
            }} =
             Actions.InviteUsers.run(
               %{channel: "C999", users: ["U123", "U456"], force: false},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "invite users validates Slack user lists" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :users}
            }} =
             Actions.InviteUsers.run(
               %{channel: "C999", users: []},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :users}
            }} =
             Actions.InviteUsers.run(
               %{channel: "C999", users: ["not-a-user"]},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "invite users returns partial failures when Slack continues valid users" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: %{id: "C999"},
              invited_users: ["U123"],
              failed_users: [%{user: "U404", error: "user_not_found", ok: false}],
              partial_failure: true
            }} =
             Actions.InviteUsers.run(
               %{channel: "C999", users: ["U123", "U404"], force: true},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated kick user action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: "C999", user: "U123"}} =
             Actions.KickUser.run(
               %{channel: "C999", user: "U123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "kick user validates Slack channel and user ids" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :channel}
            }} =
             Actions.KickUser.run(
               %{channel: "D123", user: "U123"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :user}
            }} =
             Actions.KickUser.run(
               %{channel: "C999", user: "not-a-user"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "kick user resolves scopes from conversation type" do
    {context, lease} = context_and_lease()

    no_manage_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["channels:manage", "groups:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["channels:manage"]
            }} =
             Actions.KickUser.run(
               %{channel: "C999", user: "U123"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:write"]
            }} =
             Actions.KickUser.run(
               %{channel: "G999", user: "U123"},
               %{integration_context: no_manage_context, credential_lease: lease}
             )

    assert {:ok, %{channel: "G999", user: "U123"}} =
             Actions.KickUser.run(
               %{channel: "G999", user: "U123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated open conversation action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{channel: "D123", conversation: %{id: "D123"}}} ==
             Actions.OpenConversation.run(
               %{users: ["U123"]},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "open conversation resolves scopes from DM or MPIM target" do
    {context, lease} = context_and_lease()

    no_write_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes -- ["im:write", "mpim:write"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["im:write"]
            }} =
             Actions.OpenConversation.run(
               %{users: ["U123"]},
               %{integration_context: no_write_context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["mpim:write"]
            }} =
             Actions.OpenConversation.run(
               %{users: ["U123", "U456"]},
               %{integration_context: no_write_context, credential_lease: lease}
             )

    assert {:ok, %{channel: "C456", conversation: %{is_im: false, is_mpim: true}}} =
             Actions.OpenConversation.run(
               %{users: ["U123", "U456"]},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated post ephemeral action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              user: "U123",
              message_ts: "1700000000.000200"
            }} =
             Actions.PostEphemeral.run(
               %{channel: "C123", user: "U123", text: "Only you can see this"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated post ephemeral action validates channel and user ids" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.PostEphemeral.run(
               %{channel: "general", user: "U123", text: "Only you can see this"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "ada",
              details: %{field: :user}
            }} =
             Actions.PostEphemeral.run(
               %{channel: "C123", user: "ada", text: "Only you can see this"},
               %{integration_context: context, credential_lease: lease}
             )
  end
end
