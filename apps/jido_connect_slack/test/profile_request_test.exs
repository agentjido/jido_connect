defmodule Jido.Connect.Slack.ProfileRequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Slack.Client.{Presence, ReadState}

  setup do
    previous = Application.fetch_env(:jido_connect_slack, :slack_req_options)
    Application.put_env(:jido_connect_slack, :slack_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_slack, :slack_req_options, opts)
        :error -> Application.delete_env(:jido_connect_slack, :slack_req_options)
      end
    end)
  end

  defp respond(body) do
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
  end

  test "zero expiration clears the profile status timestamp" do
    respond(%{ok: true, profile: %{status_expiration: 0}})
    assert {:ok, %{status: %{expires_at: nil}}} = Presence.clear_status(%{}, "token")
    assert {:ok, %{presence: "auto"}} = Presence.set_presence(%{presence: "auto"}, "token")

    for profile <- [
          nil,
          :invalid,
          %{status_expiration: -1},
          %{status_text: [], status_expiration: 0}
        ] do
      respond(%{ok: true, profile: profile})
      assert {:error, _} = Presence.set_status(%{}, "token")
    end
  end

  test "invalid emoji names and URLs fail the response" do
    for emoji <- [nil, %{"name" => "file:///bad"}, %{"" => "alias:test"}, %{"name" => false}] do
      respond(%{ok: true, emoji: emoji})
      assert {:error, _} = Presence.list_emoji("token")
    end
  end

  test "read state propagates authentication errors and invalid channels" do
    respond(%{ok: false, error: "invalid_auth"})
    assert {:error, _} = Presence.get_presence("token")
    assert {:error, _} = ReadState.list_unread_messages(%{}, "token")
    assert {:error, _} = ReadState.list_unread_messages(%{channel: "id"}, "token")
    respond(%{ok: true, channel: %{}, channels: [false]})
    assert {:error, _} = ReadState.list_unread_messages(%{channel: "id"}, "token")
    assert {:error, _} = ReadState.list_unread_messages(%{}, "token")
  end

  test "unread messages follow cursors and handle direct conversations without a read timestamp" do
    Req.Test.stub(__MODULE__, fn conn ->
      body =
        case List.last(conn.path_info) do
          "users.conversations" ->
            if conn.query_string =~ "cursor=next" do
              %{
                channels: [
                  %{id: "DM", is_im: true, last_read: "0000000000.000000", unread_count: 1}
                ]
              }
            else
              %{channels: [], response_metadata: %{next_cursor: "next"}}
            end

          "conversations.history" ->
            refute conn.query_string =~ "oldest"
            %{messages: [%{ts: "1.0", text: "hello"}]}
        end

      Req.Test.json(conn, Map.put(body, :ok, true))
    end)

    assert {:ok, %{count: 1, conversations: [%{type: "im"}]}} =
             ReadState.list_unread_messages(%{}, "token")
  end
end
