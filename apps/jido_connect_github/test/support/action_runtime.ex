defmodule Jido.Connect.GitHub.TestSupport.FakeGitHubClient do
  @moduledoc false

  def list_repositories(%{auth_profile: :installation, page: 2, per_page: 10}, "token") do
    {:ok,
     %{
       total_count: 1,
       repositories: [
         %{
           id: 10,
           name: "repo",
           full_name: "org/repo",
           owner: %{login: "org", type: "Organization"},
           private: true,
           default_branch: "main",
           url: "https://github.test/org/repo"
         }
       ]
     }}
  end

  def list_repositories(%{page: 2, per_page: 10}, "token") do
    {:ok,
     %{
       total_count: 1,
       repositories: [
         %{
           id: 10,
           name: "repo",
           full_name: "org/repo",
           owner: %{login: "org", type: "Organization"},
           private: true,
           default_branch: "main",
           url: "https://github.test/org/repo"
         }
       ]
     }}
  end

  def search_repositories(
        %{
          q: "jido org:acme language:elixir topic:agent archived:false fork:false",
          sort: "stars",
          direction: "desc",
          page: 2,
          per_page: 10
        },
        "token"
      ) do
    {:ok,
     %{
       total_count: 1,
       repositories: [
         %{
           id: 10,
           name: "repo",
           full_name: "acme/repo",
           owner: %{login: "acme", type: "Organization"},
           private: false,
           default_branch: "main",
           url: "https://github.test/acme/repo",
           description: "Jido connector",
           language: "Elixir",
           stargazers_count: 42,
           forks_count: 7,
           open_issues_count: 3,
           archived: false,
           fork: false,
           updated_at: "2026-04-29T10:00:00Z"
         }
       ]
     }}
  end

  def get_repository("org", "repo", "token") do
    {:ok,
     %{
       id: 10,
       name: "repo",
       full_name: "org/repo",
       owner: %{login: "org", type: "Organization"},
       private: true,
       default_branch: "main",
       permissions: %{admin: false, push: true, pull: true},
       url: "https://github.test/org/repo"
     }}
  end

  def list_branches(%{repo: "org/repo", page: 2, per_page: 10}, "token") do
    {:ok,
     [
       %{
         name: "main",
         sha: "abc123",
         commit: %{
           sha: "abc123",
           url: "https://api.github.test/repos/org/repo/commits/abc123"
         },
         protected: true,
         protection_url: "https://api.github.test/repos/org/repo/branches/main/protection"
       }
     ]}
  end

  def create_branch(
        "org/repo",
        %{branch: "feature/example", source_ref: "main"},
        "token"
      ) do
    {:ok,
     %{
       ref: "refs/heads/feature/example",
       sha: "abc123",
       url: "https://api.github.test/repos/org/repo/git/refs/heads/feature/example",
       object: %{
         sha: "abc123",
         type: "commit",
         url: "https://api.github.test/repos/org/repo/git/commits/abc123"
       }
     }}
  end

  def list_commits(
        %{repo: "org/repo", ref: "main", path: "lib/example.ex", page: 2, per_page: 10},
        "token"
      ) do
    {:ok,
     [
       %{
         sha: "abc123",
         url: "https://github.test/org/repo/commit/abc123",
         message: "Add example",
         author: %{login: "octocat", name: "Octo Cat"},
         committer: %{login: "mona", name: "Mona"},
         authored_at: "2026-04-29T10:00:00Z",
         committed_at: "2026-04-29T10:05:00Z",
         parents: [%{sha: "def456"}]
       }
     ]}
  end

  def compare_refs(
        %{repo: "org/repo", base: "main", head: "feature/ref", page: 2, per_page: 10},
        "token"
      ) do
    {:ok,
     %{
       status: "ahead",
       ahead_by: 2,
       behind_by: 0,
       total_commits: 2,
       commits: [
         %{
           sha: "abc123",
           url: "https://github.test/org/repo/commit/abc123",
           message: "Add example",
           author: %{login: "octocat", name: "Octo Cat"},
           committer: %{login: "mona", name: "Mona"},
           authored_at: "2026-04-29T10:00:00Z",
           committed_at: "2026-04-29T10:05:00Z",
           parents: [%{sha: "def456"}]
         }
       ],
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
     }}
  end

  def list_issues("org/repo", "open", "token") do
    {:ok, [%{number: 1, url: "https://github.test/1", title: "First", state: "open"}]}
  end

  def read_file("org/repo", "README.md", "main", "token") do
    {:ok,
     %{
       path: "README.md",
       name: "README.md",
       sha: "abc123",
       size: 12,
       type: "file",
       encoding: "utf-8",
       binary: false,
       content: "# Project\n",
       url: "https://api.github.test/repos/org/repo/contents/README.md",
       html_url: "https://github.test/org/repo/blob/main/README.md",
       download_url: "https://raw.github.test/org/repo/main/README.md"
     }}
  end

  def update_file(
        "org/repo",
        "README.md",
        %{
          content: "# Project\n",
          message: "Update README",
          branch: "main",
          sha: "abc123",
          committer: %{name: "Octo Cat", email: "octo@example.com"}
        },
        "token"
      ) do
    {:ok,
     %{
       sha: "def456",
       url: "https://api.github.test/repos/org/repo/contents/README.md",
       html_url: "https://github.test/org/repo/blob/main/README.md",
       download_url: "https://raw.github.test/org/repo/main/README.md",
       commit_sha: "commit123",
       commit_message: "Update README"
     }}
  end

  def list_pull_requests(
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
        "token"
      ) do
    {:ok,
     [
       %{
         number: 4,
         url: "https://github.test/pull/4",
         title: "Feature",
         state: "open",
         head: %{ref: "feature"},
         base: %{ref: "main"}
       }
     ]}
  end

  def list_pull_request_files(
        %{repo: "org/repo", pull_number: 4, page: 2, per_page: 10},
        "token"
      ) do
    {:ok,
     [
       %{
         filename: "lib/example.ex",
         status: "modified",
         additions: 12,
         deletions: 3,
         changes: 15,
         sha: "abc123",
         previous_filename: nil,
         blob_url: "https://github.test/org/repo/blob/abc123/lib/example.ex",
         raw_url: "https://github.test/org/repo/raw/abc123/lib/example.ex",
         contents_url: "https://api.github.test/repos/org/repo/contents/lib/example.ex",
         patch: "@@ -1 +1 @@"
       }
     ]}
  end

  def search_issues(
        %{
          q: "crash repo:org/repo is:pr state:open author:octocat assignee:mona label:bug",
          sort: "updated",
          direction: "desc",
          page: 2,
          per_page: 10
        },
        "token"
      ) do
    {:ok,
     %{
       total_count: 2,
       results: [
         %{
           type: :issue,
           number: 5,
           url: "https://github.test/issues/5",
           title: "Crash",
           state: "open",
           labels: [%{name: "bug"}],
           comments: 3
         },
         %{
           type: :pull_request,
           number: 6,
           url: "https://github.test/pull/6",
           title: "Fix crash",
           state: "open",
           user: %{login: "octocat"},
           updated_at: "2026-04-29T10:00:00Z"
         }
       ]
     }}
  end

  def get_pull_request("org/repo", 4, "token") do
    {:ok,
     %{
       number: 4,
       url: "https://github.test/pull/4",
       title: "Feature",
       state: "open",
       draft: false,
       merged: false,
       mergeable: true,
       mergeable_state: "clean",
       head: %{ref: "feature"},
       base: %{ref: "main"},
       issue: %{
         number: 4,
         title: "Feature",
         state: "open",
         labels: [%{name: "enhancement"}],
         assignees: [%{login: "octocat"}],
         milestone: %{title: "v1"}
       }
     }}
  end

  def dispatch_workflow(
        "org/repo",
        "ci.yml",
        %{ref: "main", inputs: %{"environment" => "staging", "deploy" => true}},
        "token"
      ) do
    {:ok, %{dispatched: true}}
  end

  def list_workflow_runs(
        %{
          repo: "org/repo",
          workflow: "ci.yml",
          branch: "main",
          status: "completed",
          event: "push",
          page: 2,
          per_page: 10
        },
        "token"
      ) do
    {:ok,
     %{
       total_count: 1,
       workflow_runs: [
         %{
           id: 22,
           name: "CI",
           number: 17,
           status: "completed",
           conclusion: "success",
           event: "push",
           branch: "main",
           sha: "abc123",
           workflow_id: 9001,
           url: "https://github.test/runs/22"
         }
       ]
     }}
  end

  def list_workflow_runs(
        %{repo: "org/repo", page: 1, per_page: 30, checkpoint: "2026-04-29T10:00:00Z"},
        "token"
      ) do
    {:ok,
     %{
       total_count: 2,
       workflow_runs: [
         %{
           id: 31,
           name: "CI",
           number: 18,
           status: "in_progress",
           conclusion: nil,
           event: "push",
           branch: "main",
           sha: "def456",
           workflow_id: 9001,
           url: "https://github.test/runs/31",
           created_at: "2026-04-29T10:00:00Z",
           updated_at: "2026-04-29T10:00:00Z"
         },
         %{
           id: 32,
           name: "CI",
           number: 19,
           status: "completed",
           conclusion: "failure",
           event: "push",
           branch: "main",
           sha: "fed654",
           workflow_id: 9001,
           url: "https://github.test/runs/32",
           created_at: "2026-04-29T10:02:00Z",
           updated_at: "2026-04-29T10:03:00Z"
         }
       ]
     }}
  end

  def list_workflow_runs(%{repo: "org/repo", page: 1, per_page: 30}, "token") do
    {:ok,
     %{
       total_count: 1,
       workflow_runs: [
         %{
           id: 31,
           name: "CI",
           number: 18,
           status: "in_progress",
           conclusion: nil,
           event: "push",
           branch: "main",
           sha: "def456",
           workflow_id: 9001,
           url: "https://github.test/runs/31",
           created_at: "2026-04-29T10:00:00Z",
           updated_at: "2026-04-29T10:00:00Z"
         }
       ]
     }}
  end

  def list_releases(%{repo: "org/repo", page: 2, per_page: 10}, "token") do
    {:ok,
     %{
       releases: [
         %{
           id: 101,
           tag_name: "v1.0.0",
           name: "v1.0.0",
           draft: false,
           prerelease: false,
           target_commitish: "main",
           author: %{login: "octocat"},
           url: "https://github.test/org/repo/releases/tag/v1.0.0",
           created_at: "2026-04-29T10:00:00Z",
           published_at: "2026-04-29T10:05:00Z"
         }
       ],
       tags: [
         %{
           name: "v1.0.0",
           sha: "abc123",
           url: "https://api.github.test/repos/org/repo/git/refs/tags/v1.0.0"
         }
       ]
     }}
  end

  def create_release(
        "org/repo",
        %{
          tag_name: "v1.0.0",
          target_commitish: "main",
          name: "v1.0.0",
          body: "Release notes",
          draft: true,
          prerelease: true,
          generate_release_notes: true,
          make_latest: "false"
        },
        "token"
      ) do
    {:ok,
     %{
       id: 102,
       tag_name: "v1.0.0",
       name: "v1.0.0",
       draft: true,
       prerelease: true,
       target_commitish: "main",
       author: %{login: "octocat"},
       url: "https://github.test/org/repo/releases/tag/v1.0.0",
       upload_url: "https://uploads.github.test/repos/org/repo/releases/102/assets{?name,label}",
       created_at: "2026-04-29T10:00:00Z",
       body: "Release notes"
     }}
  end

  def upload_release_asset(
        "https://uploads.github.test/repos/org/repo/releases/102/assets{?name,label}",
        %{
          name: "dist.zip",
          label: "Distribution",
          content_type: "application/zip",
          content_base64: "emlwLWJ5dGVz"
        },
        "token"
      ) do
    {:ok,
     %{
       id: 201,
       node_id: "RA_kwDO",
       name: "dist.zip",
       label: "Distribution",
       state: "uploaded",
       content_type: "application/zip",
       size: 9,
       download_count: 0,
       url: "https://api.github.test/repos/org/repo/releases/assets/201",
       browser_download_url: "https://github.test/org/repo/releases/download/v1.0.0/dist.zip",
       created_at: "2026-04-29T10:10:00Z",
       updated_at: "2026-04-29T10:10:00Z",
       uploader: %{login: "octocat"}
     }}
  end

  def list_workflow_run_jobs(
        %{repo: "org/repo", run_id: 22, filter: "latest", page: 2, per_page: 10},
        "token"
      ) do
    {:ok,
     %{
       total_count: 1,
       ci_status: "failure",
       jobs: [
         %{
           id: 33,
           run_id: 22,
           run_attempt: 1,
           name: "test",
           status: "completed",
           conclusion: "failure",
           ci_status: "failure",
           steps: [
             %{
               number: 1,
               name: "checkout",
               status: "completed",
               conclusion: "success",
               ci_status: "success"
             },
             %{
               number: 2,
               name: "mix test",
               status: "completed",
               conclusion: "failure",
               ci_status: "failure"
             }
           ],
           url: "https://github.test/runs/22/job/33"
         }
       ]
     }}
  end

  def rerun_workflow_run("org/repo", 22, %{failed_only: true}, "token") do
    {:ok, %{rerun_requested: true}}
  end

  def cancel_workflow_run("org/repo", 22, "token") do
    {:ok, %{cancel_requested: true}}
  end

  def create_issue("org/repo", %{title: "Bug", body: nil, labels: []}, "token") do
    {:ok, %{number: 2, url: "https://github.test/2", title: "Bug", state: "open"}}
  end

  def add_issue_labels("org/repo", 2, ["bug", "triage"], "token") do
    {:ok,
     [
       %{name: "bug", color: "d73a4a", description: "Something is not working"},
       %{name: "triage", color: "ededed"}
     ]}
  end

  def remove_issue_label("org/repo", 2, "bug", "token") do
    {:ok, [%{name: "triage", color: "ededed"}]}
  end

  def assign_issue("org/repo", 2, ["octocat", "mona"], "token") do
    {:ok,
     %{
       number: 2,
       url: "https://github.test/2",
       title: "Bug",
       state: "open",
       assignees: [
         %{login: "octocat", id: 1, type: "User"},
         %{login: "mona", id: 2, type: "User"}
       ]
     }}
  end

  def create_pull_request(
        "org/repo",
        %{
          title: "Feature",
          body: "Implements the feature",
          head: "octo:feature",
          base: "main",
          draft: true,
          maintainer_can_modify: false
        },
        "token"
      ) do
    {:ok,
     %{
       number: 5,
       url: "https://github.test/pull/5",
       title: "Feature",
       state: "open",
       draft: true,
       maintainer_can_modify: false,
       head: %{ref: "feature"},
       base: %{ref: "main"}
     }}
  end

  def update_pull_request(
        "org/repo",
        5,
        %{
          title: "Updated feature",
          body: "Updated body",
          base: "release",
          state: "open",
          maintainer_can_modify: true,
          draft: false
        },
        "token"
      ) do
    {:ok,
     %{
       number: 5,
       url: "https://github.test/pull/5",
       title: "Updated feature",
       state: "open",
       draft: false,
       maintainer_can_modify: true,
       head: %{ref: "feature"},
       base: %{ref: "release"}
     }}
  end

  def request_pull_request_reviewers(
        "org/repo",
        5,
        %{reviewers: ["octocat"], team_reviewers: ["core"]},
        "token"
      ) do
    {:ok,
     %{
       number: 5,
       url: "https://github.test/pull/5",
       title: "Feature",
       state: "open",
       requested_reviewers: [%{login: "octocat", id: 1, type: "User"}],
       requested_teams: [%{slug: "core", name: "Core", id: 2}]
     }}
  end

  def create_pull_request_review_comment(
        "org/repo",
        5,
        %{
          body: "Consider extracting this helper",
          commit_id: "abc123",
          path: "lib/example.ex",
          line: 12,
          side: "RIGHT"
        },
        "token"
      ) do
    {:ok,
     %{
       id: 44,
       url: "https://github.test/pull/5#discussion-diff-44",
       body: "Consider extracting this helper",
       path: "lib/example.ex",
       line: 12,
       side: "RIGHT"
     }}
  end

  def create_pull_request_review_comment(
        "org/repo",
        5,
        %{
          body: "Consider extracting this helper",
          commit_id: "abc123",
          path: "lib/example.ex",
          position: 3
        },
        "token"
      ) do
    {:ok,
     %{
       id: 45,
       url: "https://github.test/pull/5#discussion-diff-45",
       body: "Consider extracting this helper",
       path: "lib/example.ex",
       position: 3
     }}
  end

  def merge_pull_request(
        "org/repo",
        5,
        %{
          merge_method: "squash",
          commit_title: "Merge feature",
          commit_message: "Ship the feature",
          sha: "abc123"
        },
        "token"
      ) do
    {:ok,
     %{
       sha: "def456",
       merged: true,
       message: "Pull Request successfully merged"
     }}
  end

  def update_issue("org/repo", 2, %{title: "Bug", labels: ["bug"], type: "Bug"}, "token") do
    {:ok, %{number: 2, url: "https://github.test/2", title: "Bug", state: "open"}}
  end

  def create_issue_comment("org/repo", 2, "Ship it", "token") do
    {:ok, %{id: 3, url: "https://github.test/comments/3", body: "Ship it"}}
  end

  def list_issue_comments(
        %{
          repo: "org/repo",
          issue_number: 2,
          since: "2026-04-29T10:00:00Z",
          page: 2,
          per_page: 10
        },
        "token"
      ) do
    {:ok,
     [
       %{
         id: 3,
         url: "https://github.test/comments/3",
         body: "Ship it",
         user: %{login: "octocat"},
         author_association: "MEMBER",
         created_at: "2026-04-29T10:01:00Z",
         updated_at: "2026-04-29T10:02:00Z"
       }
     ]}
  end

  def list_new_issues("org/repo", nil, "token") do
    {:ok,
     [
       %{
         number: 3,
         url: "https://github.test/3",
         title: "Third",
         updated_at: "2026-04-24T20:00:00Z"
       }
     ]}
  end

  def list_updated_pull_requests("org/repo", nil, "token") do
    {:ok,
     [
       %{
         number: 7,
         url: "https://github.test/pulls/7",
         title: "Seventh",
         state: "open",
         updated_at: "2026-04-29T10:00:00Z"
       }
     ]}
  end

  def list_updated_pull_requests("org/repo", "2026-04-29T10:00:00Z", "token") do
    {:ok,
     [
       %{
         number: 7,
         url: "https://github.test/pulls/7",
         title: "Seventh duplicate",
         state: "open",
         updated_at: "2026-04-29T10:00:00Z"
       },
       %{
         number: 8,
         url: "https://github.test/pulls/8",
         title: "Eighth",
         state: "open",
         updated_at: "2026-04-29T10:02:00Z"
       }
     ]}
  end
end

defmodule Jido.Connect.GitHub.TestSupport.ActionRuntime do
  @moduledoc false

  # Connections and leases shared by the GitHub action and sensor tests.

  import ExUnit.Assertions

  alias Jido.Connect
  alias Jido.Connect.GitHub.TestSupport.FakeGitHubClient

  def context_and_lease(opts \\ []) do
    profile = Keyword.get(opts, :profile, :user)
    scopes = Keyword.get(opts, :scopes, default_scopes(profile))
    lease_metadata = Keyword.get(opts, :lease_metadata, %{})
    github_client = Keyword.get(opts, :github_client, FakeGitHubClient)

    connection =
      Connect.Connection.new!(%{
        id: "conn_1",
        provider: :github,
        profile: profile,
        tenant_id: "tenant_1",
        owner_type: owner_type(profile),
        owner_id: "user_1",
        status: :connected,
        scopes: scopes
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.new!(%{
        connection_id: "conn_1",
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        fields: %{access_token: "token", github_client: github_client},
        metadata: lease_metadata,
        profile: profile
      })

    {context, lease}
  end

  defp default_scopes(:installation),
    do: [
      "actions:read",
      "actions:write",
      "metadata:read",
      "issues:read",
      "issues:write",
      "pull_requests:read",
      "contents:write"
    ]

  defp default_scopes(_profile), do: ["repo"]

  defp owner_type(:installation), do: :installation
  defp owner_type(_profile), do: :user

  def availability_for(availability, tool) do
    Enum.find(availability, &(&1.tool == tool)) || flunk("missing availability for #{tool}")
  end
end
