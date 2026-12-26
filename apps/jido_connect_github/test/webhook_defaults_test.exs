defmodule Jido.Connect.GitHub.WebhookDefaultsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.GitHub.Webhook.Normalizer

  test "push references distinguish tags from unknown and absent refs" do
    assert {:ok, %{ref: %{name: "v1", type: "tag"}}} =
             Normalizer.normalize_signal("push", %{"ref" => "refs/tags/v1"})

    assert {:ok, %{ref: %{name: "other", type: "unknown"}}} =
             Normalizer.normalize_signal("push", %{"ref" => "other"})

    assert {:ok, %{ref: nil, commits: [], head_commit: nil}} =
             Normalizer.normalize_signal("push", %{"commits" => :invalid, "pusher" => false})
  end

  for {event, action} <- [
        {"issues", "opened"},
        {"issue_comment", "created"},
        {"pull_request", "opened"},
        {"pull_request_review", "submitted"},
        {"pull_request_review_comment", "created"},
        {"release", "published"},
        {"workflow_run", "completed"}
      ] do
    test "#{event} keeps a stable shape with absent optional records" do
      payload = %{
        "action" => unquote(action),
        "issue" => false,
        "comment" => false,
        "pull_request" => false,
        "review" => false,
        "release" => false,
        "workflow_run" => false
      }

      assert {:ok, signal} = Normalizer.normalize_signal(unquote(event), payload)
      assert is_map(signal)
    end
  end
end
