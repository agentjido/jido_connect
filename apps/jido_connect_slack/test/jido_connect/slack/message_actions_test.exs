defmodule Jido.Connect.Slack.MessageActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Slack.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Slack.Actions

  test "generated get thread replies action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              thread_ts: "1700000000.000100",
              messages: [
                %{text: "Root", ts: "1700000000.000100", reply_count: 1},
                %{text: "Reply", thread_ts: "1700000000.000100"}
              ],
              reply_count: 1,
              latest_reply: "1700000001.000200",
              next_cursor: "next",
              has_more: true
            }} =
             Actions.GetThreadReplies.run(
               %{channel: "C123", ts: "1700000000.000100", limit: 100},
               %{integration_context: context, credential_lease: lease}
             )
  end

  # Legacy private channels carry G IDs. Slack's answer does not name the
  # channel, so the recorded first page of the private channel's thread
  # stands in for the answer from such a channel. The stub stands before the
  # denied read, so a read that the scope check let through would fail at
  # the stub instead of reaching Slack.
  test "get thread replies resolves history scopes from conversation type" do
    {context, lease} = context_and_lease()
    lease = without_fake_client(lease)
    stub_slack_api()
    parent = "1793975621.272189"

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["groups:history"]
            }} =
             Actions.GetThreadReplies.run(
               %{channel: "G123", ts: parent},
               %{integration_context: context, credential_lease: lease}
             )

    private_context = %{
      context
      | connection: %{
          context.connection
          | scopes: context.connection.scopes ++ ["groups:history"]
        }
    }

    expect_thread_page("thread_replies_private_channel", "G123", parent)

    assert {:ok, %{channel: "G123", thread_ts: ^parent, messages: [%{ts: ^parent} | _replies]}} =
             Actions.GetThreadReplies.run(
               %{channel: "G123", ts: parent},
               %{integration_context: private_context, credential_lease: lease}
             )
  end

  # Slack gives private channels and group DMs C IDs too, so an explicit
  # conversation_type decides the scope even for a C channel. A granted read
  # runs the default client under Req.Test on the recorded first page of a
  # thread in each conversation of the test workspace: the prepared thread
  # in the public channel, and the bot-only threads in the private channel
  # and the group DM, both with C IDs, and in the bot DM.
  test "get thread replies needs the history scope of an explicit conversation type" do
    {context, lease} = context_and_lease()
    lease = without_fake_client(lease)
    stub_slack_api()

    threads = [
      {"public_channel", "channels:history", "C0CEEB41FU0", "1793371034.447499",
       "thread_replies_pages"},
      {"private_channel", "groups:history", "C0CD4JEJ9V5", "1793975621.272189",
       "thread_replies_private_channel"},
      {"im", "im:history", "D0CD4G48UFR", "1793975633.560959", "thread_replies_im"},
      {"mpim", "mpim:history", "C0CDELYPYKF", "1793975646.078169", "thread_replies_mpim"}
    ]

    history_scopes = Enum.map(threads, &elem(&1, 1))
    other_scopes = context.connection.scopes -- history_scopes

    for {type, scope, channel, parent, fixture} <- threads do
      run = fn scopes ->
        Actions.GetThreadReplies.run(
          %{channel: channel, ts: parent, conversation_type: type},
          %{
            integration_context: %{context | connection: %{context.connection | scopes: scopes}},
            credential_lease: lease
          }
        )
      end

      assert {:error, %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: [^scope]}} =
               run.(other_scopes ++ (history_scopes -- [scope]))

      expect_thread_page(fixture, channel, parent)

      assert {:ok,
              %{
                channel: ^channel,
                thread_ts: ^parent,
                messages: [%{ts: ^parent} | _replies],
                has_more: true
              }} = run.(other_scopes ++ [scope])
    end
  end

  test "generated post message action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              ts: "1700000000.000100",
              message: %{text: "Hello"}
            }} =
             Actions.PostMessage.run(
               %{channel: "C123", text: "Hello"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated search messages action delegates with query helpers and pagination" do
    {context, lease} = context_and_lease(profile: :user)

    assert {:ok,
            %{
              query: "deploy in:#general from:<@U123> after:2026-04-01 has:link",
              messages: [
                %{
                  type: "message",
                  user: "U123",
                  username: "ada",
                  text: "deploy finished",
                  ts: "1700000000.000100",
                  channel: %{id: "C123", name: "general", is_private: false},
                  permalink: "https://example.slack.com/archives/C123/p1700000000000100",
                  team: "T123"
                }
              ],
              total_count: 1,
              pagination: %{page: 2, per_page: 10, total_count: 1},
              paging: %{page: 2, count: 10, total: 1},
              next_cursor: "next"
            }} =
             Actions.SearchMessages.run(
               %{
                 query: "deploy",
                 in: "#general",
                 from: "<@U123>",
                 after: "2026-04-01",
                 has: "link",
                 sort: "timestamp",
                 sort_dir: "desc",
                 count: 10,
                 page: 2,
                 highlight: true
               },
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated search files action delegates with query helpers and normalized output" do
    {context, lease} = context_and_lease(profile: :user)

    assert {:ok,
            %{
              query: "report in:#general from:<@U123> after:2026-04-01 has:pdf",
              files: [
                %{
                  id: "F123",
                  created: 1_700_000_000,
                  timestamp: 1_700_000_000,
                  name: "report.pdf",
                  title: "Report",
                  mimetype: "application/pdf",
                  filetype: "pdf",
                  pretty_type: "PDF",
                  user: "U123",
                  size: 1234,
                  permalink: "https://example.slack.com/files/U123/F123/report.pdf",
                  channels: ["C123"],
                  comments_count: 1
                }
              ],
              total_count: 1,
              pagination: %{page: 2, per_page: 10, total_count: 1},
              paging: %{page: 2, count: 10, total: 1},
              next_cursor: "next"
            }} =
             Actions.SearchFiles.run(
               %{
                 query: "report",
                 in: "#general",
                 from: "<@U123>",
                 after: "2026-04-01",
                 has: "pdf",
                 sort: "timestamp",
                 sort_dir: "desc",
                 count: 10,
                 page: 2,
                 highlight: true
               },
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated schedule message action delegates through integration runtime" do
    {context, lease} = context_and_lease()
    post_at = System.system_time(:second) + 60

    assert {:ok,
            %{
              channel: "C123",
              scheduled_message_id: "Q123",
              post_at: ^post_at,
              message: %{text: "Later", type: "delayed_message"}
            }} =
             Actions.ScheduleMessage.run(
               %{channel: "C123", text: "Later", post_at: post_at},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated schedule message action validates post_at" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: 1,
              details: %{field: :post_at}
            }} =
             Actions.ScheduleMessage.run(
               %{channel: "C123", text: "Later", post_at: 1},
               %{integration_context: context, credential_lease: lease}
             )

    post_at = System.system_time(:second) + 121 * 24 * 60 * 60

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: ^post_at,
              details: %{field: :post_at}
            }} =
             Actions.ScheduleMessage.run(
               %{channel: "C123", text: "Later", post_at: post_at},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated unschedule message action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              scheduled_message_id: "Q123"
            }} =
             Actions.UnscheduleMessage.run(
               %{channel: "C123", scheduled_message_id: "Q123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated update message action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              ts: "1700000000.000100",
              message: %{text: "Updated"}
            }} =
             Actions.UpdateMessage.run(
               %{channel: "C123", ts: "1700000000.000100", text: "Updated"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated delete message action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              ts: "1700000000.000100"
            }} =
             Actions.DeleteMessage.run(
               %{channel: "C123", ts: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated delete message action accepts Slack user-token connections" do
    {context, lease} = context_and_lease(profile: :user, access_token: "user-token")

    assert {:ok,
            %{
              channel: "C123",
              ts: "1700000000.000100"
            }} =
             Actions.DeleteMessage.run(
               %{channel: "C123", ts: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated add reaction action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              timestamp: "1700000000.000100",
              name: "thumbsup"
            }} =
             Actions.AddReaction.run(
               %{channel: "C123", timestamp: "1700000000.000100", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated remove reaction action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              timestamp: "1700000000.000100",
              name: "thumbsup"
            }} =
             Actions.RemoveReaction.run(
               %{channel: "C123", timestamp: "1700000000.000100", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated list reactions action delegates message and file targets through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              type: "message",
              channel: "C123",
              timestamp: "1700000000.000100",
              message: %{"text" => "Hello"},
              reactions: [%{"name" => "thumbsup", "count" => 1, "users" => ["U123"]}]
            }} =
             Actions.ListReactions.run(
               %{channel: "C123", timestamp: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:ok,
            %{
              type: "file",
              file_id: "F123",
              file: %{"name" => "report.txt"},
              reactions: [%{"name" => "eyes", "count" => 2, "users" => ["U123", "U456"]}]
            }} =
             Actions.ListReactions.run(
               %{file: "F123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated add pin action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              type: "message",
              channel: "C123",
              timestamp: "1700000000.000100"
            }} =
             Actions.AddPin.run(
               %{channel: "C123", timestamp: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated list pins action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: "C123",
              items: [
                %{
                  type: "message",
                  channel: "C123",
                  timestamp: "1700000000.000100",
                  created: 1_700_000_001,
                  created_by: "U123",
                  message: %{"text" => "Pinned"}
                },
                %{
                  type: "file",
                  created: 1_700_000_002,
                  created_by: "U456",
                  file: %{"id" => "F123"}
                }
              ]
            }} =
             Actions.ListPins.run(
               %{channel: "C123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated remove pin action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              type: "message",
              channel: "C123",
              timestamp: "1700000000.000100"
            }} =
             Actions.RemovePin.run(
               %{channel: "C123", timestamp: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated upload file action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              file_id: "F123",
              files: [%{"id" => "F123", "title" => "Report"}]
            }} =
             Actions.UploadFile.run(
               %{
                 channel_id: "C123",
                 filename: "report.txt",
                 content: "Hello file",
                 title: "Report",
                 initial_comment: "Here is the report"
               },
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated share file action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              file_id: "F123",
              files: [%{"id" => "F123", "title" => "Report"}]
            }} =
             Actions.ShareFile.run(
               %{
                 file_id: "F123",
                 channels: "C123,C456",
                 title: "Report",
                 initial_comment: "Here is the report"
               },
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated delete file action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{file_id: "F123"}} =
             Actions.DeleteFile.run(
               %{file_id: "F123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated add reaction action validates channel timestamp and name" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.AddReaction.run(
               %{channel: "general", timestamp: "1700000000.000100", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "1700000000",
              details: %{field: :timestamp}
            }} =
             Actions.AddReaction.run(
               %{channel: "C123", timestamp: "1700000000", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: ":thumbsup:",
              details: %{field: :name}
            }} =
             Actions.AddReaction.run(
               %{channel: "C123", timestamp: "1700000000.000100", name: ":thumbsup:"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated remove reaction action validates channel timestamp and name" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.RemoveReaction.run(
               %{channel: "general", timestamp: "1700000000.000100", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "1700000000",
              details: %{field: :timestamp}
            }} =
             Actions.RemoveReaction.run(
               %{channel: "C123", timestamp: "1700000000", name: "thumbsup"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: ":thumbsup:",
              details: %{field: :name}
            }} =
             Actions.RemoveReaction.run(
               %{channel: "C123", timestamp: "1700000000.000100", name: ":thumbsup:"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated list reactions action validates target shape" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :target}
            }} =
             Actions.ListReactions.run(
               %{},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "1700000000",
              details: %{field: :timestamp}
            }} =
             Actions.ListReactions.run(
               %{channel: "C123", timestamp: "1700000000"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              details: %{field: :target}
            }} =
             Actions.ListReactions.run(
               %{channel: "C123", timestamp: "1700000000.000100", file: "F123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated add pin action validates message item shape" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.AddPin.run(
               %{channel: "general", timestamp: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "1700000000",
              details: %{field: :timestamp}
            }} =
             Actions.AddPin.run(
               %{channel: "C123", timestamp: "1700000000"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated list pins action validates channel shape" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.ListPins.run(
               %{channel: "general"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated remove pin action validates message item shape" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "general",
              details: %{field: :channel}
            }} =
             Actions.RemovePin.run(
               %{channel: "general", timestamp: "1700000000.000100"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_input,
              subject: "1700000000",
              details: %{field: :timestamp}
            }} =
             Actions.RemovePin.run(
               %{channel: "C123", timestamp: "1700000000"},
               %{integration_context: context, credential_lease: lease}
             )
  end
end
