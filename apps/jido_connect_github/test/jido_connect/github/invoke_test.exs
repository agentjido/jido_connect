defmodule Jido.Connect.GitHub.InvokeTest do
  use ExUnit.Case, async: true

  import Jido.Connect.GitHub.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.GitHub.TestSupport.FakeGitHubClient

  test "invokes GitHub list issue action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{issues: [%{number: 1, title: "First"}]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.list",
               %{repo: "org/repo"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list issues with pagination on the first call to an unloaded client" do
    {context, lease} = context_and_lease(github_client: Connect.GitHub.Client)

    # Use a fresh VM so test order and coverage instrumentation cannot load the client first.
    {:ok, peer, _node} =
      :peer.start(%{connection: :standard_io, args: [~c"+S", ~c"2", ~c"-pa" | :code.get_path()]})

    on_exit(fn -> :peer.stop(peer) end)

    probe =
      quote do
        import ExUnit.Assertions

        {:ok, _apps} = Application.ensure_all_started(:jido_connect_github)
        Application.put_env(:jido_connect_github, :github_req_options, plug: {Req.Test, :issues})
        test_pid = self()

        Req.Test.expect(:issues, fn conn ->
          assert conn.method == "GET"
          assert conn.request_path == "/repos/org/repo/issues"
          send(test_pid, {:issue_list_query, URI.decode_query(conn.query_string)})
          Req.Test.json(conn, [])
        end)

        assert :code.is_loaded(Connect.GitHub.Client) == false

        assert {:ok,
                %{issues: [], page: %{number: 2, per_page: 10, item_count: 0, complete: true}}} =
                 Connect.invoke(
                   Connect.GitHub.integration(),
                   "github.issue.list",
                   %{repo: "org/repo", page: 2, per_page: 10},
                   context: var!(context),
                   credential_lease: var!(lease)
                 )

        assert_received {:issue_list_query, %{"page" => "2", "per_page" => "10"}}
        Req.Test.verify!()
      end

    assert {:ok, _binding} =
             :peer.call(
               peer,
               Code,
               :eval_quoted,
               [probe, [context: context, lease: lease]],
               30_000
             )
  end

  test "invokes GitHub read file action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              repo: "org/repo",
              path: "README.md",
              name: "README.md",
              encoding: "utf-8",
              binary: false,
              content: "# Project\n"
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.read",
               %{repo: "org/repo", path: "README.md", ref: "main"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub file update action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              repo: "org/repo",
              path: "README.md",
              sha: "def456",
              commit_sha: "commit123",
              commit_message: "Update README"
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.update",
               %{
                 repo: "org/repo",
                 path: "README.md",
                 content: "# Project\n",
                 message: "Update README",
                 branch: "main",
                 sha: "abc123",
                 committer: %{name: "Octo Cat", email: "octo@example.com"}
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list repositories action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              total_count: 1,
              repositories: [%{id: 10, full_name: "org/repo", owner: %{login: "org"}}]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.repo.list",
               %{page: 2, per_page: 10},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub installation repository action through injected client and lease" do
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
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.installation_repository.list",
               %{page: 2, per_page: 10},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub get repository action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              id: 10,
              name: "repo",
              full_name: "org/repo",
              permissions: %{pull: true}
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.repo.get",
               %{owner: "org", name: "repo"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list branches action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              branches: [
                %{
                  name: "main",
                  sha: "abc123",
                  protected: true,
                  protection_url:
                    "https://api.github.test/repos/org/repo/branches/main/protection"
                }
              ]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.branch.list",
               %{repo: "org/repo", page: 2, per_page: 10},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub create branch action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              repo: "org/repo",
              branch: "feature/example",
              ref: "refs/heads/feature/example",
              sha: "abc123"
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.branch.create",
               %{repo: "org/repo", branch: "feature/example", source_ref: "main"},
               context: context,
               credential_lease: lease
             )
  end

  test "validates GitHub create branch source inputs before client calls" do
    credentials = %{access_token: "token", github_client: FakeGitHubClient}
    handler = Jido.Connect.GitHub.Handlers.Actions.CreateBranch

    assert {:error, %Connect.Error.ValidationError{reason: :missing_source, subject: :source}} =
             handler.run(%{repo: "org/repo", branch: "feature/example"}, %{
               credentials: credentials
             })

    assert {:error, %Connect.Error.ValidationError{reason: :missing_source, subject: :source}} =
             handler.run(%{repo: "org/repo", branch: "feature/example", source_ref: ""}, %{
               credentials: credentials
             })

    assert {:error, %Connect.Error.ValidationError{reason: :ambiguous_source, subject: :source}} =
             handler.run(
               %{
                 repo: "org/repo",
                 branch: "feature/example",
                 source_ref: "main",
                 source_sha: "abc123"
               },
               %{credentials: credentials}
             )

    assert {:error, %Connect.Error.ConfigError{key: :github_client}} =
             handler.run(
               %{repo: "org/repo", branch: "feature/example", source_sha: "abc123"},
               %{credentials: %{access_token: "token"}}
             )
  end

  test "invokes GitHub update issue action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{number: 2, title: "Bug", state: "open"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.update",
               %{repo: "org/repo", issue_number: 2, title: "Bug", labels: ["bug"], type: "Bug"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list pull requests action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              pull_requests: [
                %{number: 4, title: "Feature", head: %{ref: "feature"}, base: %{ref: "main"}}
              ]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.list",
               %{
                 repo: "org/repo",
                 state: "open",
                 head: "octo:feature",
                 base: "main",
                 sort: "updated",
                 direction: "asc",
                 page: 2,
                 per_page: 10
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub get pull request action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              pull_request: %{
                number: 4,
                title: "Feature",
                mergeable: true,
                mergeable_state: "clean",
                head: %{ref: "feature"},
                base: %{ref: "main"},
                issue: %{
                  labels: [%{name: "enhancement"}],
                  assignees: [%{login: "octocat"}],
                  milestone: %{title: "v1"}
                }
              }
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.get",
               %{repo: "org/repo", pull_number: 4},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub list pull request files action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              files: [
                %{
                  filename: "lib/example.ex",
                  status: "modified",
                  additions: 12,
                  deletions: 3,
                  changes: 15,
                  sha: "abc123"
                }
              ]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request_file.list",
               %{repo: "org/repo", pull_number: 4, page: 2, per_page: 10},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub create pull request action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{number: 5, title: "Feature", state: "open"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.create",
               %{
                 repo: "org/repo",
                 title: "Feature",
                 body: "Implements the feature",
                 head: "octo:feature",
                 base: "main",
                 draft: true,
                 maintainer_can_modify: false,
                 risk: "low",
                 confirmation: "approved"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub update pull request action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{number: 5, title: "Updated feature", state: "open"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.update",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 title: "Updated feature",
                 body: "Updated body",
                 base: "release",
                 state: "open",
                 maintainer_can_modify: true,
                 draft: false
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub merge pull request action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{sha: "def456", merged: true, message: "Pull Request successfully merged"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.merge",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 merge_method: "squash",
                 commit_title: "Merge feature",
                 commit_message: "Ship the feature",
                 sha: "abc123"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub request pull request reviewers action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              number: 5,
              title: "Feature",
              state: "open",
              requested_reviewers: [%{login: "octocat"}],
              requested_teams: [%{slug: "core"}]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.reviewers.request",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 reviewers: ["octocat"],
                 team_reviewers: ["core"]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes GitHub create pull request review comment action through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              id: 44,
              body: "Consider extracting this helper",
              path: "lib/example.ex",
              line: 12,
              side: "RIGHT"
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.review_comment.create",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 body: "Consider extracting this helper",
                 commit_id: "abc123",
                 path: "lib/example.ex",
                 line: 12,
                 side: "RIGHT"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "rejects ambiguous pull request review comment locations" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{reason: :ambiguous_location, subject: :position}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.review_comment.create",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 body: "Consider extracting this helper",
                 commit_id: "abc123",
                 path: "lib/example.ex",
                 position: 3,
                 line: 12,
                 side: "RIGHT"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "validates pull request review comment location shapes" do
    credentials = %{access_token: "token", github_client: FakeGitHubClient}

    base = %{
      repo: "org/repo",
      pull_number: 5,
      body: "Consider extracting this helper",
      commit_id: "abc123",
      path: "lib/example.ex"
    }

    handler = Jido.Connect.GitHub.Handlers.Actions.CreatePullRequestReviewComment

    assert {:ok, %{id: 45, position: 3}} =
             handler.run(Map.put(base, :position, 3), %{credentials: credentials})

    assert {:error, %Connect.Error.ValidationError{reason: :missing_location, subject: :position}} =
             handler.run(base, %{credentials: credentials})

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_location, subject: :line}} =
             handler.run(Map.merge(base, %{line: 0, side: "RIGHT"}), %{credentials: credentials})

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_side, subject: :side}} =
             handler.run(Map.merge(base, %{line: 12, side: "CENTER"}), %{credentials: credentials})

    assert {:error,
            %Connect.Error.ValidationError{reason: :missing_start_side, subject: :start_side}} =
             handler.run(Map.merge(base, %{line: 12, side: "RIGHT", start_line: 10}), %{
               credentials: credentials
             })

    assert {:error,
            %Connect.Error.ValidationError{reason: :missing_start_line, subject: :start_line}} =
             handler.run(Map.merge(base, %{line: 12, side: "RIGHT", start_side: "RIGHT"}), %{
               credentials: credentials
             })

    assert {:error,
            %Connect.Error.ValidationError{reason: :invalid_line_range, subject: :start_line}} =
             handler.run(
               Map.merge(base, %{line: 12, side: "RIGHT", start_line: 13, start_side: "RIGHT"}),
               %{credentials: credentials}
             )

    assert {:error,
            %Connect.Error.ValidationError{reason: :ambiguous_location, subject: :position}} =
             handler.run(Map.merge(base, %{position: 3, side: "RIGHT"}), %{
               credentials: credentials
             })
  end

  test "rejects empty reviewer lists before requesting pull request reviewers" do
    {context, lease} = context_and_lease()

    assert {:error, %Connect.Error.ValidationError{reason: :empty_reviewers, subject: :reviewers}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.reviewers.request",
               %{repo: "org/repo", pull_number: 5, reviewers: [], team_reviewers: []},
               context: context,
               credential_lease: lease
             )
  end

  test "GitHub App installation connections use installation-specific scopes" do
    {context, lease} =
      context_and_lease(profile: :installation, scopes: ["metadata:read", "issues:read"])

    assert {:ok, %{issues: [%{number: 1, title: "First"}]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.list",
               %{repo: "org/repo"},
               context: context,
               credential_lease: lease
             )

    read_context = %{
      context
      | connection: %{context.connection | scopes: ["metadata:read", "contents:read"]}
    }

    assert {:ok, %{path: "README.md", content: "# Project\n"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.read",
               %{repo: "org/repo", path: "README.md", ref: "main"},
               context: read_context,
               credential_lease: lease
             )

    assert {:ok, %{full_name: "org/repo"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.repo.get",
               %{owner: "org", name: "repo"},
               context: context,
               credential_lease: lease
             )

    missing_write = %{context | connection: %{context.connection | scopes: ["metadata:read"]}}

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["contents:read"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.read",
               %{repo: "org/repo", path: "README.md", ref: "main"},
               context: missing_write,
               credential_lease: lease
             )

    write_context = %{
      context
      | connection: %{context.connection | scopes: ["metadata:read", "contents:write"]}
    }

    assert {:ok, %{sha: "def456", commit_sha: "commit123"}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.update",
               %{
                 repo: "org/repo",
                 path: "README.md",
                 content: "# Project\n",
                 message: "Update README",
                 branch: "main",
                 sha: "abc123",
                 committer: %{name: "Octo Cat", email: "octo@example.com"}
               },
               context: write_context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["contents:write"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.file.update",
               %{
                 repo: "org/repo",
                 path: "README.md",
                 content: "# Project\n",
                 message: "Update README"
               },
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["issues:write"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.create",
               %{repo: "org/repo", title: "Bug"},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["issues:write"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.add",
               %{repo: "org/repo", issue_number: 2, labels: ["bug"]},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["issues:write"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.label.remove",
               %{repo: "org/repo", issue_number: 2, label: "bug"},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{reason: :missing_scopes, missing_scopes: ["issues:write"]}} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.issue.assign",
               %{repo: "org/repo", issue_number: 2, assignees: ["octocat"]},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["pull_requests:write"]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.create",
               %{repo: "org/repo", title: "Feature", head: "octo:feature", base: "main"},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["pull_requests:write"]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.update",
               %{repo: "org/repo", pull_number: 5, title: "Updated feature"},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["pull_requests:write"]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.reviewers.request",
               %{repo: "org/repo", pull_number: 5, reviewers: ["octocat"]},
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["pull_requests:write"]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.review_comment.create",
               %{
                 repo: "org/repo",
                 pull_number: 5,
                 body: "Consider extracting this helper",
                 commit_id: "abc123",
                 path: "lib/example.ex",
                 line: 12,
                 side: "RIGHT"
               },
               context: missing_write,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["pull_requests:write", "contents:write"]
            }} =
             Connect.invoke(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.merge",
               %{repo: "org/repo", pull_number: 5, merge_method: "merge"},
               context: missing_write,
               credential_lease: lease
             )
  end
end
