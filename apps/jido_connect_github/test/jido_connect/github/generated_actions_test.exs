defmodule Jido.Connect.GitHub.GeneratedActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.GitHub.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.GitHub
  alias Jido.Connect.GitHub.Actions
  alias Jido.Connect.GitHub.TestSupport.FakeGitHubClient

  test "generated action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{issues: [%{number: 1, title: "First"}]}} =
             Actions.ListIssues.run(%{repo: "org/repo"}, %{
               integration_context: context,
               credential_lease: lease
             })
  end

  test "generated add issue labels action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              labels: [
                %{name: "bug", color: "d73a4a", description: "Something is not working"},
                %{name: "triage", color: "ededed"}
              ]
            }} =
             Actions.AddIssueLabels.run(
               %{repo: "org/repo", issue_number: 2, labels: ["bug", "triage"]},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated remove issue label action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{labels: [%{name: "triage", color: "ededed"}]}} =
             Actions.RemoveIssueLabel.run(
               %{repo: "org/repo", issue_number: 2, label: "bug"},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated repository action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 1,
              repositories: [%{id: 10, full_name: "org/repo", owner: %{login: "org"}}]
            }} =
             Actions.ListRepositories.run(%{page: 2, per_page: 10}, %{
               integration_context: context,
               credential_lease: lease
             })
  end

  test "generated repository search action delegates with query helpers and pagination" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 1,
              repositories: [
                %{
                  id: 10,
                  full_name: "acme/repo",
                  owner: %{login: "acme"},
                  stargazers_count: 42
                }
              ]
            }} =
             Actions.SearchRepositories.run(
               %{
                 query: "jido",
                 org: "acme",
                 language: "elixir",
                 topic: "agent",
                 archived: false,
                 fork: false,
                 sort: "stars",
                 page: 2,
                 per_page: 10
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated get repository action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              id: 10,
              full_name: "org/repo",
              owner: %{login: "org"},
              permissions: %{pull: true}
            }} =
             Actions.GetRepository.run(%{owner: "org", name: "repo"}, %{
               integration_context: context,
               credential_lease: lease
             })
  end

  test "generated branch list action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok, %{branches: [%{name: "main", sha: "abc123", protected: true}]}} =
             Actions.ListBranches.run(
               %{repo: "org/repo", page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated branch create action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              repo: "org/repo",
              branch: "feature/example",
              ref: "refs/heads/feature/example",
              sha: "abc123"
            }} =
             Actions.CreateBranch.run(
               %{repo: "org/repo", branch: "feature/example", source_ref: "main"},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated commit list action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              commits: [
                %{
                  sha: "abc123",
                  message: "Add example",
                  author: %{login: "octocat"},
                  committer: %{login: "mona"},
                  parents: [%{sha: "def456"}]
                }
              ]
            }} =
             Actions.ListCommits.run(
               %{repo: "org/repo", ref: "main", path: "lib/example.ex", page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated compare refs action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              status: "ahead",
              ahead_by: 2,
              behind_by: 0,
              total_commits: 2,
              commits: [%{sha: "abc123", message: "Add example"}],
              files: [%{filename: "lib/example.ex", status: "modified", changes: 15}]
            }} =
             Actions.CompareRefs.run(
               %{repo: "org/repo", base: "main", head: "feature/ref", page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated installation repository action delegates to integration invoke runtime" do
    {context, lease} =
      context_and_lease(
        profile: :installation,
        lease_metadata: %{permissions: %{"metadata" => "read", "issues" => "write"}}
      )

    assert {:ok,
            %{
              total_count: 1,
              permissions: %{"metadata" => "read", "issues" => "write"},
              repositories: [%{id: 10, full_name: "org/repo", owner: %{login: "org"}}]
            }} =
             Actions.ListInstallationRepositories.run(
               %{page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated workflow run action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 1,
              workflow_runs: [%{id: 22, name: "CI", status: "completed"}]
            }} =
             Actions.ListWorkflowRuns.run(
               %{
                 repo: "org/repo",
                 workflow: "ci.yml",
                 branch: "main",
                 status: "completed",
                 event: "push",
                 page: 2,
                 per_page: 10
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated release action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              releases: [
                %{
                  id: 101,
                  tag_name: "v1.0.0",
                  draft: false,
                  prerelease: false,
                  author: %{login: "octocat"}
                }
              ],
              tags: [%{name: "v1.0.0", sha: "abc123"}]
            }} =
             Actions.ListReleases.run(
               %{repo: "org/repo", page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated release create action delegates with publication settings" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              id: 102,
              tag_name: "v1.0.0",
              draft: true,
              prerelease: true,
              author: %{login: "octocat"}
            }} =
             Actions.CreateRelease.run(
               %{
                 repo: "org/repo",
                 tag_name: "v1.0.0",
                 target_commitish: "main",
                 name: "v1.0.0",
                 body: "Release notes",
                 draft: true,
                 prerelease: true,
                 generate_release_notes: true,
                 make_latest: "false"
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated release asset upload action delegates with base64 content" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              id: 201,
              name: "dist.zip",
              label: "Distribution",
              state: "uploaded",
              content_type: "application/zip",
              size: 9,
              download_count: 0,
              uploader: %{login: "octocat"}
            } = asset} =
             Actions.UploadReleaseAsset.run(
               %{
                 repo: "org/repo",
                 upload_url:
                   "https://uploads.github.test/repos/org/repo/releases/102/assets{?name,label}",
                 name: "dist.zip",
                 label: "Distribution",
                 content_type: "application/zip",
                 content_base64: "emlwLWJ5dGVz"
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )

    refute Map.has_key?(asset, :content)
    refute Map.has_key?(asset, :content_base64)
  end

  test "generated workflow run job action delegates with normalized CI status" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 1,
              ci_status: "failure",
              jobs: [
                %{
                  id: 33,
                  name: "test",
                  ci_status: "failure",
                  steps: [
                    %{number: 1, name: "checkout", ci_status: "success"},
                    %{number: 2, name: "mix test", ci_status: "failure"}
                  ]
                }
              ]
            }} =
             Actions.ListWorkflowRunJobs.run(
               %{repo: "org/repo", run_id: 22, filter: "latest", page: 2, per_page: 10},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated workflow run rerun action delegates with confirmation metadata" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              rerun_requested: true,
              repo: "org/repo",
              run_id: 22,
              failed_only: true
            }} =
             Actions.RerunWorkflowRun.run(
               %{repo: "org/repo", run_id: 22, failed_only: true},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated workflow run cancel action delegates with confirmation metadata" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              cancel_requested: true,
              repo: "org/repo",
              run_id: 22
            }} =
             Actions.CancelWorkflowRun.run(
               %{repo: "org/repo", run_id: 22},
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated issue search action delegates with query helpers and pagination" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 2,
              results: [
                %{type: :issue, number: 5, title: "Crash", labels: [%{name: "bug"}]},
                %{type: :pull_request, number: 6, title: "Fix crash", user: %{login: "octocat"}}
              ]
            }} =
             Actions.SearchIssues.run(
               %{
                 repo: "org/repo",
                 query: "crash",
                 type: "pull_request",
                 state: "open",
                 author: "octocat",
                 assignee: "mona",
                 label: "bug",
                 page: 2,
                 per_page: 10
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated workflow dispatch action delegates to integration invoke runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              dispatched: true,
              repo: "org/repo",
              workflow: "ci.yml",
              ref: "main"
            }} =
             Actions.DispatchWorkflow.run(
               %{
                 repo: "org/repo",
                 workflow: "ci.yml",
                 ref: "main",
                 inputs: %{"environment" => "staging", "deploy" => true}
               },
               %{
                 integration_context: context,
                 credential_lease: lease
               }
             )
  end

  test "generated action rejects missing runtime context before provider execution" do
    assert {:error, %Connect.Error.AuthError{reason: :context_required}} =
             Actions.ListIssues.run(%{repo: "org/repo"}, %{})
  end

  test "validates required action input fields" do
    assert {:error, %Connect.Error.ValidationError{reason: :input, details: details}} =
             Connect.invoke(GitHub.integration(), "github.issue.list", %{},
               context: %{tenant_id: "tenant_1", actor: %{id: "user_1", type: :user}},
               credential_lease: %{
                 connection_id: "conn_1",
                 expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
                 fields: %{github_client: FakeGitHubClient}
               }
             )

    assert [%Zoi.Error{code: :required, path: [:repo]}] = details.errors
  end
end
