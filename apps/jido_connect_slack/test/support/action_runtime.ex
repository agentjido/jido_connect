defmodule Jido.Connect.Slack.TestSupport.FakeSlackClient do
  @moduledoc false

  def list_channels(%{types: "public_channel"}, "token") do
    {:ok,
     %{
       channels: [
         %{
           id: "C123",
           name: "general",
           is_archived: false,
           is_private: false,
           is_member: true
         }
       ],
       next_cursor: ""
     }}
  end

  def list_channels(%{types: "private_channel"}, "token") do
    {:ok,
     %{
       channels: [
         %{
           id: "G123",
           name: "private",
           is_archived: false,
           is_private: true,
           is_member: true
         }
       ],
       next_cursor: ""
     }}
  end

  def get_thread_replies(
        %{channel: "C123", ts: "1700000000.000100", limit: 100},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       thread_ts: "1700000000.000100",
       messages: [
         %{
           type: "message",
           user: "U123",
           text: "Root",
           ts: "1700000000.000100",
           reply_count: 1,
           latest_reply: "1700000001.000200"
         },
         %{
           type: "message",
           user: "U456",
           text: "Reply",
           ts: "1700000001.000200",
           thread_ts: "1700000000.000100"
         }
       ],
       next_cursor: "next",
       has_more: true
     }}
  end

  def search_messages(
        %{
          query: "deploy in:#general from:<@U123> after:2026-04-01 has:link",
          sort: "timestamp",
          sort_dir: "desc",
          count: 10,
          page: 2,
          highlight: true
        },
        "token"
      ) do
    {:ok,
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
     }}
  end

  def search_files(
        %{
          query: "report in:#general from:<@U123> after:2026-04-01 has:pdf",
          sort: "timestamp",
          sort_dir: "desc",
          count: 10,
          page: 2,
          highlight: true
        },
        "token"
      ) do
    {:ok,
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
     }}
  end

  def list_conversation_members(%{channel: "C123", limit: 100}, "token") do
    {:ok,
     %{
       channel: "C123",
       members: ["U123", "U456"],
       next_cursor: "next"
     }}
  end

  def list_conversation_members(%{channel: "G123"}, "token") do
    {:ok,
     %{
       channel: "G123",
       members: ["U789"],
       next_cursor: ""
     }}
  end

  def get_conversation_info(%{channel: "C123"}, "token") do
    {:ok,
     %{
       channel: "C123",
       conversation: %{
         "id" => "C123",
         "name" => "general",
         "is_channel" => true,
         "is_private" => false
       }
     }}
  end

  def get_conversation_info(%{channel: "G123"}, "token") do
    {:ok,
     %{
       channel: "G123",
       conversation: %{
         "id" => "G123",
         "name" => "private",
         "is_group" => true,
         "is_private" => true
       }
     }}
  end

  def get_conversation_info(%{channel: "D123"}, "token") do
    {:ok,
     %{
       channel: "D123",
       conversation: %{
         "id" => "D123",
         "is_im" => true,
         "user" => "U123"
       }
     }}
  end

  def get_conversation_info(%{channel: "CMP123"}, "token") do
    {:ok,
     %{
       channel: "CMP123",
       conversation: %{
         "id" => "CMP123",
         "is_mpim" => true,
         "name" => "mpdm-user-1--user-2-1"
       }
     }}
  end

  def create_channel(%{name: "project-updates", is_private: false}, "token") do
    {:ok,
     %{
       channel: %{
         id: "C999",
         name: "project-updates",
         is_archived: false,
         is_private: false,
         is_member: true
       }
     }}
  end

  def create_channel(%{name: "secret-updates", is_private: true}, "token") do
    {:ok,
     %{
       channel: %{
         id: "G999",
         name: "secret-updates",
         is_archived: false,
         is_private: true,
         is_member: true
       }
     }}
  end

  def archive_conversation(%{channel: "C999"}, "token") do
    {:ok, %{channel: "C999"}}
  end

  def archive_conversation(%{channel: "G999"}, "token") do
    {:ok, %{channel: "G999"}}
  end

  def unarchive_conversation(%{channel: "C999"}, "token") do
    {:ok, %{channel: "C999"}}
  end

  def unarchive_conversation(%{channel: "G999"}, "token") do
    {:ok, %{channel: "G999"}}
  end

  def rename_conversation(%{channel: "C999", name: "renamed-channel"}, "token") do
    {:ok,
     %{
       channel: %{
         id: "C999",
         name: "renamed-channel",
         is_archived: false,
         is_private: false,
         is_member: true
       }
     }}
  end

  def rename_conversation(%{channel: "G999", name: "renamed-private"}, "token") do
    {:ok,
     %{
       channel: %{
         id: "G999",
         name: "renamed-private",
         is_archived: false,
         is_private: true,
         is_member: true
       }
     }}
  end

  def invite_conversation(%{channel: "C999", users: ["U123", "U456"], force: false}, "token") do
    {:ok,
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
     }}
  end

  def invite_conversation(%{channel: "C999", users: ["U123", "U404"], force: true}, "token") do
    {:ok,
     %{
       channel: %{id: "C999"},
       invited_users: ["U123"],
       failed_users: [%{user: "U404", error: "user_not_found", ok: false}],
       partial_failure: true
     }}
  end

  def kick_conversation(%{channel: "C999", user: "U123"}, "token") do
    {:ok, %{channel: "C999", user: "U123"}}
  end

  def kick_conversation(%{channel: "G999", user: "U123"}, "token") do
    {:ok, %{channel: "G999", user: "U123"}}
  end

  # Shaped like the recordings conversations_open_im and conversations_open_mpim:
  # without return_im Slack returns only the DM's ID, and a group DM carries a
  # C ID and no member list.
  def open_conversation(%{users: ["U123"], return_im: false}, "token") do
    {:ok, %{channel: "D123", conversation: %{id: "D123"}}}
  end

  def open_conversation(%{users: ["U123", "U456"], return_im: false}, "token") do
    {:ok,
     %{
       channel: "C456",
       conversation: %{
         id: "C456",
         is_im: false,
         is_mpim: true,
         is_private: true,
         is_open: true
       }
     }}
  end

  def post_message(
        %{channel: "C123", text: "Hello", reply_broadcast: false},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       ts: "1700000000.000100",
       message: %{text: "Hello"}
     }}
  end

  def post_ephemeral(
        %{channel: "C123", user: "U123", text: "Only you can see this"},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       user: "U123",
       message_ts: "1700000000.000200"
     }}
  end

  def schedule_message(
        %{channel: "C123", text: "Later", post_at: post_at, reply_broadcast: false},
        "token"
      )
      when is_integer(post_at) do
    {:ok,
     %{
       channel: "C123",
       scheduled_message_id: "Q123",
       post_at: post_at,
       message: %{text: "Later", type: "delayed_message"}
     }}
  end

  def delete_scheduled_message(
        %{channel: "C123", scheduled_message_id: "Q123"},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       scheduled_message_id: "Q123"
     }}
  end

  def update_message(
        %{channel: "C123", ts: "1700000000.000100", text: "Updated"},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       ts: "1700000000.000100",
       message: %{text: "Updated"}
     }}
  end

  def delete_message(
        %{channel: "C123", ts: "1700000000.000100"},
        token
      )
      when token in ["token", "user-token"] do
    {:ok,
     %{
       channel: "C123",
       ts: "1700000000.000100"
     }}
  end

  def add_reaction(
        %{channel: "C123", timestamp: "1700000000.000100", name: "thumbsup"},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       timestamp: "1700000000.000100",
       name: "thumbsup"
     }}
  end

  def remove_reaction(
        %{channel: "C123", timestamp: "1700000000.000100", name: "thumbsup"},
        "token"
      ) do
    {:ok,
     %{
       channel: "C123",
       timestamp: "1700000000.000100",
       name: "thumbsup"
     }}
  end

  def get_reactions(
        %{channel: "C123", timestamp: "1700000000.000100"},
        "token"
      ) do
    {:ok,
     %{
       type: "message",
       channel: "C123",
       timestamp: "1700000000.000100",
       message: %{
         "type" => "message",
         "text" => "Hello",
         "ts" => "1700000000.000100",
         "reactions" => [%{"name" => "thumbsup", "count" => 1, "users" => ["U123"]}]
       },
       reactions: [%{"name" => "thumbsup", "count" => 1, "users" => ["U123"]}]
     }}
  end

  def get_reactions(%{file: "F123"}, "token") do
    {:ok,
     %{
       type: "file",
       file_id: "F123",
       file: %{
         "id" => "F123",
         "name" => "report.txt",
         "reactions" => [%{"name" => "eyes", "count" => 2, "users" => ["U123", "U456"]}]
       },
       reactions: [%{"name" => "eyes", "count" => 2, "users" => ["U123", "U456"]}]
     }}
  end

  def list_pins(%{channel: "C123"}, "token") do
    {:ok,
     %{
       channel: "C123",
       items: [
         %{
           type: "message",
           channel: "C123",
           timestamp: "1700000000.000100",
           created: 1_700_000_001,
           created_by: "U123",
           message: %{"text" => "Pinned", "ts" => "1700000000.000100"}
         },
         %{
           type: "file",
           created: 1_700_000_002,
           created_by: "U456",
           file: %{"id" => "F123", "name" => "report.txt"}
         }
       ]
     }}
  end

  def add_pin(%{channel: "C123", timestamp: "1700000000.000100"}, "token") do
    {:ok,
     %{
       type: "message",
       channel: "C123",
       timestamp: "1700000000.000100"
     }}
  end

  def remove_pin(%{channel: "C123", timestamp: "1700000000.000100"}, "token") do
    {:ok,
     %{
       type: "message",
       channel: "C123",
       timestamp: "1700000000.000100"
     }}
  end

  def upload_file(
        %{
          channel_id: "C123",
          filename: "report.txt",
          content: "Hello file",
          title: "Report",
          initial_comment: "Here is the report"
        },
        "token"
      ) do
    {:ok,
     %{
       file_id: "F123",
       files: [%{"id" => "F123", "title" => "Report"}]
     }}
  end

  def share_file(
        %{
          file_id: "F123",
          channels: "C123,C456",
          title: "Report",
          initial_comment: "Here is the report"
        },
        "token"
      ) do
    {:ok,
     %{
       file_id: "F123",
       files: [%{"id" => "F123", "title" => "Report"}]
     }}
  end

  def delete_file(%{file_id: "F123"}, "token") do
    {:ok, %{file_id: "F123"}}
  end

  def auth_test("token") do
    {:ok,
     %{
       "team_id" => "T123",
       "team" => "Demo",
       "url" => "https://demo.slack.com/",
       "user_id" => "U123",
       "user" => "demo-user",
       "bot_id" => "B123",
       "enterprise_id" => "E123",
       "is_enterprise_install" => true
     }}
  end

  def list_users(%{limit: 100}, "token") do
    {:ok,
     %{
       users: [
         %{
           id: "U123",
           team_id: "T123",
           name: "ada",
           real_name: "Ada Lovelace",
           deleted: false,
           is_bot: false,
           is_app_user: false,
           profile: %{"email" => "ada@example.com"}
         }
       ],
       next_cursor: "next"
     }}
  end

  def user_info(%{user: "U123"}, "token") do
    {:ok,
     %{
       user: %{
         id: "U123",
         team_id: "T123",
         name: "ada",
         real_name: "Ada Lovelace",
         deleted: false,
         is_bot: false,
         is_app_user: false,
         profile: %{
           email: "ada@example.com",
           display_name: "ada",
           real_name: "Ada Lovelace"
         }
       }
     }}
  end

  def user_info(%{user: "B123"}, "token") do
    {:ok,
     %{
       user: %{
         id: "B123",
         team_id: "T123",
         name: "build-bot",
         real_name: "Build Bot",
         deleted: false,
         is_bot: true,
         is_app_user: false,
         profile: %{
           bot_id: "B999",
           display_name: "build-bot",
           real_name: "Build Bot"
         }
       }
     }}
  end

  def lookup_user_by_email(%{email: "ada@example.com"}, "token") do
    {:ok,
     %{
       user: %{
         id: "U123",
         team_id: "T123",
         name: "ada",
         real_name: "Ada Lovelace",
         deleted: false,
         is_bot: false,
         is_app_user: false,
         profile: %{
           email: "ada@example.com",
           display_name: "ada",
           real_name: "Ada Lovelace"
         }
       }
     }}
  end

  def lookup_user_by_email(%{email: "app@example.com"}, "token") do
    {:ok,
     %{
       user: %{
         id: "UAPP",
         team_id: "T123",
         name: "workflow-app",
         real_name: "Workflow App",
         deleted: false,
         is_bot: false,
         is_app_user: true,
         profile: %{}
       }
     }}
  end

  def lookup_user_by_email(%{email: "bot@example.com"}, "token") do
    {:ok,
     %{
       user: %{
         id: "B123",
         team_id: "T123",
         name: "build-bot",
         real_name: "Build Bot",
         deleted: false,
         is_bot: true,
         is_app_user: false,
         profile: nil
       }
     }}
  end

  def team_info(%{team_id: "T123"}, "token") do
    {:ok,
     %{
       team: %{
         "id" => "T123",
         "name" => "Demo",
         "domain" => "demo",
         "email_domain" => "demo.example",
         "enterprise_id" => "E123",
         "enterprise_name" => "Example Enterprise"
       }
     }}
  end
end

defmodule Jido.Connect.Slack.TestSupport.ActionRuntime do
  @moduledoc false

  # Connections, leases and stubs shared by the Slack action and sensor tests.

  import ExUnit.Assertions

  alias Jido.Connect
  alias Jido.Connect.Slack.TestSupport.FakeSlackClient
  alias Jido.Connect.TestSupport.LiveSmoke

  def assert_metadata_only_sensor(sensor, trigger_id) do
    assert sensor.trigger_id() == trigger_id
    assert sensor.signal_type() == trigger_id
    assert sensor.signal_source() == "/jido/connect/slack"
    assert sensor.runtime_mode() == :metadata_only

    assert %{runtime_mode: :metadata_only} = sensor.jido_connect_projection()
    assert {:ok, state} = sensor.init(%{}, %{})

    assert {:error,
            %Connect.Error.ExecutionError{
              phase: :webhook_runtime,
              details: %{
                trigger_id: ^trigger_id,
                runtime_mode: :metadata_only
              }
            }} = sensor.handle_event(:anything, state)
  end

  def context_and_lease(opts \\ []) do
    profile = Keyword.get(opts, :profile, :bot)
    access_token = Keyword.get(opts, :access_token, "token")

    connection =
      Connect.Connection.new!(%{
        id: "slack-team-T123",
        provider: :slack,
        profile: profile,
        tenant_id: "tenant_1",
        owner_type: if(profile == :user, do: :user, else: :tenant),
        owner_id: if(profile == :user, do: "user_1", else: "T123"),
        status: :connected,
        scopes: [
          "channels:read",
          "channels:manage",
          "channels:history",
          "groups:write",
          "im:write",
          "mpim:write",
          "chat:write",
          "files:write",
          "pins:read",
          "pins:write",
          "reactions:read",
          "reactions:write",
          "search:read",
          "team:read",
          "users:read",
          "users:read.email"
        ]
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.new!(%{
        connection_id: "slack-team-T123",
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        fields: %{access_token: access_token, slack_client: FakeSlackClient}
      })

    {context, lease}
  end

  # Without `slack_client` in the lease the action uses the package's default
  # client.
  def without_fake_client(lease) do
    %{lease | fields: Map.delete(lease.fields, :slack_client)}
  end

  # The test helper points the package's Req options at the :slack_api stub;
  # this checks when the test exits that every expected request came.
  def stub_slack_api, do: Req.Test.verify_on_exit!()

  # Answers one conversations.replies request for `channel` and `ts` with the
  # recorded page `fixture`.
  def expect_thread_page(fixture, channel, ts) do
    page = LiveSmoke.fixture!(:slack, fixture)

    Req.Test.expect(:slack_api, fn conn ->
      assert conn.request_path == "/api/conversations.replies"
      assert %{"channel" => ^channel, "ts" => ^ts} = URI.decode_query(conn.query_string)
      Req.Test.json(conn, page)
    end)
  end
end
