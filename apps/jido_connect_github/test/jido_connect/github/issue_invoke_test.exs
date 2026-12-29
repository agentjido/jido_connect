defmodule Jido.Connect.GitHub.IssueInvokeTest do
  use ExUnit.Case, async: true

  import Jido.Connect.GitHub.TestSupport.ActionRuntime

  alias Jido.Connect

  test "invokes GitHub create issue action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{number: 2, title: "Bug", state: "open"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.create",
               %{repo: "org/repo", title: "Bug"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub add issue labels action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              labels: [
                %{name: "bug", color: "d73a4a", description: "Something is not working"},
                %{name: "triage", color: "ededed"}
              ]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.add",
               %{repo: "org/repo", issue_number: 2, labels: ["bug", "triage"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub remove issue label action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{labels: [%{name: "triage", color: "ededed"}]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.remove",
               %{repo: "org/repo", issue_number: 2, label: "bug"},
               context: context,
               credential_lease: lease
             )
  end

  test "rejects empty label list before adding issue labels" do
    {context, lease} = context_and_lease()

    assert {:error, %Connect.Error.ValidationError{reason: :empty_labels, subject: :labels}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.add",
               %{repo: "org/repo", issue_number: 2, labels: []},
               context: context,
               credential_lease: lease
             )
  end

  test "rejects blank label before removing an issue label" do
    {context, lease} = context_and_lease()

    assert {:error, %Connect.Error.ValidationError{reason: :empty_label, subject: :label}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.remove",
               %{repo: "org/repo", issue_number: 2, label: ""},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub assign issue action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              number: 2,
              title: "Bug",
              state: "open",
              assignees: [%{login: "octocat"}, %{login: "mona"}]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.assign",
               %{repo: "org/repo", issue_number: 2, assignees: ["octocat", "mona"]},
               context: context,
               credential_lease: lease
             )
  end

  test "rejects empty assignee list before assigning issue" do
    {context, lease} = context_and_lease()

    assert {:error, %Connect.Error.ValidationError{reason: :empty_assignees, subject: :assignees}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.assign",
               %{repo: "org/repo", issue_number: 2, assignees: []},
               context: context,
               credential_lease: lease
             )
  end

  test "rejects blank assignee logins before assigning issue" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{reason: :invalid_assignees, subject: :assignees}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.assign",
               %{repo: "org/repo", issue_number: 2, assignees: ["octocat", " "]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub create issue comment action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{id: 3, body: "Ship it"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue_comment.create",
               %{repo: "org/repo", issue_number: 2, body: "Ship it"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list issue comments action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              comments: [
                %{
                  id: 3,
                  body: "Ship it",
                  user: %{login: "octocat"},
                  author_association: "MEMBER",
                  created_at: "2026-04-29T10:01:00Z",
                  updated_at: "2026-04-29T10:02:00Z"
                }
              ]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue_comment.list",
               %{
                 repo: "org/repo",
                 issue_number: 2,
                 since: "2026-04-29T10:00:00Z",
                 page: 2,
                 per_page: 10
               },
               context: context,
               credential_lease: lease
             )
  end
end
