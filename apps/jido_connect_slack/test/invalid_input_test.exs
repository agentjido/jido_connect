defmodule Jido.Connect.Slack.InvalidInputTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ValidationError
  alias Jido.Connect.Slack.Handlers.Actions.{InviteUsers, ListReactions, SetStatus}

  @runtime %{credentials: %{slack_client: __MODULE__}}

  test "rejects invalid reaction targets before requesting a client" do
    for input <- [
          %{},
          %{file: false},
          %{file: "bad"},
          %{file_comment: "bad"},
          %{file: "F123", file_comment: false},
          %{channel: "C123", file: "F123"},
          %{timestamp: "1.123456"},
          %{channel: "C123"},
          %{channel: false, timestamp: "1.123456"},
          %{channel: "invalid", timestamp: "1.123456"},
          %{channel: "C123", timestamp: false},
          %{channel: "C123", timestamp: "invalid"}
        ] do
      assert {:error, %ValidationError{}} = ListReactions.run(input, @runtime)
    end
  end

  test "rejects malformed status fields and expiration times" do
    for input <- [
          %{},
          %{text: "  "},
          %{text: "ready", emoji: ""},
          %{text: "ready", emoji: ":ok:", expires_at: 17},
          %{text: "ready", emoji: ":ok:", expires_at: "invalid"}
        ] do
      assert {:error, %ValidationError{}} = SetStatus.run(input, @runtime)
    end
  end

  test "rejects incomplete invite targets" do
    for input <- [
          %{},
          %{channel: "bad"},
          %{channel: "C123"},
          %{channel: "C123", users: [123]},
          %{channel: "C123", users: List.duplicate("U1", 1_001)},
          %{channel: "C123", users: []},
          %{channel: "C123", users: ["bad"]}
        ] do
      assert {:error, %ValidationError{}} = InviteUsers.run(input, @runtime)
    end
  end
end
