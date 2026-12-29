defmodule Jido.Connect.GitHub.ActionMetadataTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.GitHub.Actions

  test "generated action metadata tracks the DSL action" do
    projection = Actions.CreateIssue.jido_connect_projection()

    assert projection.action_id == "github.issue.create"
    assert projection.label == "Create issue"
    assert Enum.map(projection.input, & &1.name) == [:repo, :title, :body, :labels]
    assert Enum.map(projection.output, & &1.name) == [:number, :url, :title, :state]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :issue
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CreateIssue.name() == "github_issue_create"

    assert Actions.CreateIssue.description() ==
             "Create a GitHub issue."
  end

  test "generated add issue labels action metadata tracks required label fields" do
    projection = Actions.AddIssueLabels.jido_connect_projection()

    assert projection.action_id == "github.issue.label.add"
    assert projection.label == "Add labels to issue"
    assert Enum.map(projection.input, & &1.name) == [:repo, :issue_number, :labels]
    assert Enum.map(projection.output, & &1.name) == [:labels]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :issue
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.AddIssueLabels.name() == "github_issue_label_add"
  end

  test "generated remove issue label action metadata tracks required label fields" do
    projection = Actions.RemoveIssueLabel.jido_connect_projection()

    assert projection.action_id == "github.issue.label.remove"
    assert projection.label == "Remove label from issue"
    assert Enum.map(projection.input, & &1.name) == [:repo, :issue_number, :label]
    assert Enum.map(projection.output, & &1.name) == [:labels]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :issue
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.RemoveIssueLabel.name() == "github_issue_label_remove"
  end

  test "generated assign issue action metadata tracks required assignee fields" do
    projection = Actions.AssignIssue.jido_connect_projection()

    assert projection.action_id == "github.issue.assign"
    assert projection.label == "Assign issue"
    assert Enum.map(projection.input, & &1.name) == [:repo, :issue_number, :assignees]
    assert Enum.map(projection.output, & &1.name) == [:number, :url, :title, :state, :assignees]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :issue
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.AssignIssue.name() == "github_issue_assign"
  end

  test "generated issue comment action metadata tracks high-risk DSL fields" do
    projection = Actions.CreateIssueComment.jido_connect_projection()

    assert projection.action_id == "github.issue_comment.create"
    assert projection.label == "Create issue comment"
    assert Enum.map(projection.input, & &1.name) == [:repo, :issue_number, :body]
    assert Enum.map(projection.output, & &1.name) == [:id, :url, :body]
    assert projection.data_classification == :message_content
    assert projection.risk == :external_write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :comment
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CreateIssueComment.name() == "github_issue_comment_create"
  end

  test "generated issue comment list action metadata tracks pagination fields" do
    projection = Actions.ListIssueComments.jido_connect_projection()

    assert projection.action_id == "github.issue_comment.list"
    assert projection.label == "List issue comments"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :issue_number,
             :since,
             :page,
             :per_page
           ]

    assert Enum.map(projection.output, & &1.name) == [:comments]
    assert projection.data_classification == :message_content
    assert projection.risk == :read
    assert projection.resource == :comment
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListIssueComments.name() == "github_issue_comment_list"
  end

  test "generated update issue action metadata tracks editable fields" do
    projection = Actions.UpdateIssue.jido_connect_projection()

    assert projection.action_id == "github.issue.update"
    assert projection.label == "Update issue"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :issue_number,
             :title,
             :body,
             :state,
             :labels,
             :milestone,
             :assignees,
             :type
           ]

    assert Enum.map(projection.output, & &1.name) == [:number, :url, :title, :state]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :issue
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.UpdateIssue.name() == "github_issue_update"
  end

  test "generated pull request list action metadata tracks filter fields" do
    projection = Actions.ListPullRequests.jido_connect_projection()

    assert projection.action_id == "github.pull_request.list"
    assert projection.label == "List pull requests"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :state,
             :head,
             :base,
             :sort,
             :direction,
             :page,
             :per_page
           ]

    assert Enum.map(projection.output, & &1.name) == [:pull_requests, :page]
    assert projection.risk == :read
    assert projection.resource == :pull_request
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListPullRequests.name() == "github_pull_request_list"
  end

  test "generated branch list action metadata tracks pagination fields" do
    projection = Actions.ListBranches.jido_connect_projection()

    assert projection.action_id == "github.branch.list"
    assert projection.label == "List branches"
    assert Enum.map(projection.input, & &1.name) == [:repo, :page, :per_page]
    assert Enum.map(projection.output, & &1.name) == [:branches]
    assert projection.risk == :read
    assert projection.resource == :branch
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListBranches.name() == "github_branch_list"
  end

  test "generated branch create action metadata tracks source fields" do
    projection = Actions.CreateBranch.jido_connect_projection()

    assert projection.action_id == "github.branch.create"
    assert projection.label == "Create branch"
    assert Enum.map(projection.input, & &1.name) == [:repo, :branch, :source_ref, :source_sha]
    assert Enum.map(projection.output, & &1.name) == [:repo, :branch, :ref, :sha, :url, :object]
    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :branch
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CreateBranch.name() == "github_branch_create"
  end

  test "generated commit list action metadata tracks ref, path, and pagination fields" do
    projection = Actions.ListCommits.jido_connect_projection()

    assert projection.action_id == "github.commit.list"
    assert projection.label == "List commits"
    assert Enum.map(projection.input, & &1.name) == [:repo, :ref, :path, :page, :per_page]
    assert Enum.map(projection.output, & &1.name) == [:commits]
    assert projection.risk == :read
    assert projection.resource == :commit
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListCommits.name() == "github_commit_list"
  end

  test "generated compare refs action metadata tracks refs and stable output fields" do
    projection = Actions.CompareRefs.jido_connect_projection()

    assert projection.action_id == "github.ref.compare"
    assert projection.label == "Compare refs"
    assert Enum.map(projection.input, & &1.name) == [:repo, :base, :head, :page, :per_page]

    assert Enum.map(projection.output, & &1.name) == [
             :status,
             :ahead_by,
             :behind_by,
             :total_commits,
             :commits,
             :files
           ]

    assert projection.risk == :read
    assert projection.resource == :ref
    assert projection.verb == :get
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CompareRefs.name() == "github_ref_compare"
  end

  test "generated file read action metadata tracks path, ref, and content metadata fields" do
    projection = Actions.ReadFile.jido_connect_projection()

    assert projection.action_id == "github.file.read"
    assert projection.label == "Read file contents"
    assert Enum.map(projection.input, & &1.name) == [:repo, :path, :ref]

    assert Enum.map(projection.output, & &1.name) == [
             :repo,
             :path,
             :name,
             :sha,
             :size,
             :type,
             :encoding,
             :binary,
             :content,
             :content_base64,
             :url,
             :html_url,
             :download_url
           ]

    assert projection.risk == :read
    assert projection.resource == :file
    assert projection.verb == :read
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ReadFile.name() == "github_file_read"
  end

  test "generated file update action metadata tracks branch, message, sha, and committer fields" do
    projection = Actions.UpdateFile.jido_connect_projection()

    assert projection.action_id == "github.file.update"
    assert projection.label == "Create or update file contents"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :path,
             :content,
             :message,
             :branch,
             :sha,
             :committer
           ]

    assert Enum.map(projection.output, & &1.name) == [
             :repo,
             :path,
             :sha,
             :url,
             :html_url,
             :download_url,
             :commit_sha,
             :commit_message
           ]

    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :file
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.UpdateFile.name() == "github_file_update"
  end

  test "generated repository search action metadata tracks query helpers and pagination fields" do
    projection = Actions.SearchRepositories.jido_connect_projection()

    assert projection.action_id == "github.repo.search"
    assert projection.label == "Search repositories"

    assert Enum.map(projection.input, & &1.name) == [
             :query,
             :user,
             :org,
             :language,
             :topic,
             :visibility,
             :archived,
             :fork,
             :sort,
             :direction,
             :page,
             :per_page
           ]

    assert Enum.map(projection.output, & &1.name) == [:repositories, :total_count]
    assert projection.risk == :read
    assert projection.resource == :repository
    assert projection.verb == :search
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.SearchRepositories.name() == "github_repo_search"
  end

  test "generated issue search action metadata tracks query helper and pagination fields" do
    projection = Actions.SearchIssues.jido_connect_projection()

    assert projection.action_id == "github.issue.search"
    assert projection.label == "Search issues and pull requests"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :query,
             :type,
             :state,
             :author,
             :assignee,
             :label,
             :sort,
             :direction,
             :page,
             :per_page
           ]

    assert Enum.map(projection.output, & &1.name) == [:results, :total_count]
    assert projection.risk == :read
    assert projection.resource == :issue
    assert projection.verb == :search
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.SearchIssues.name() == "github_issue_search"
  end

  test "generated workflow run list action metadata tracks filter fields" do
    projection = Actions.ListWorkflowRuns.jido_connect_projection()

    assert projection.action_id == "github.workflow_run.list"
    assert projection.label == "List workflow runs"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :workflow,
             :branch,
             :status,
             :event,
             :page,
             :per_page
           ]

    assert Enum.map(projection.output, & &1.name) == [:workflow_runs, :total_count, :page]
    assert projection.risk == :read
    assert projection.resource == :workflow_run
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListWorkflowRuns.name() == "github_workflow_run_list"
  end

  test "generated workflow run job list action metadata tracks run and pagination fields" do
    projection = Actions.ListWorkflowRunJobs.jido_connect_projection()

    assert projection.action_id == "github.workflow_run.job.list"
    assert projection.label == "List workflow run jobs"
    assert Enum.map(projection.input, & &1.name) == [:repo, :run_id, :filter, :page, :per_page]
    assert Enum.map(projection.output, & &1.name) == [:jobs, :total_count, :ci_status]
    assert projection.risk == :read
    assert projection.resource == :workflow_run_job
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.ListWorkflowRunJobs.name() ==
             "github_workflow_run_job_list"
  end

  test "generated release list action metadata tracks pagination fields" do
    projection = Actions.ListReleases.jido_connect_projection()

    assert projection.action_id == "github.release.list"
    assert projection.label == "List releases"
    assert Enum.map(projection.input, & &1.name) == [:repo, :page, :per_page]
    assert Enum.map(projection.output, & &1.name) == [:releases, :tags]
    assert projection.risk == :read
    assert projection.resource == :release
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.ListReleases.name() == "github_release_list"
  end

  test "generated release create action metadata tracks publication settings" do
    projection = Actions.CreateRelease.jido_connect_projection()

    assert projection.action_id == "github.release.create"
    assert projection.label == "Create release"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :tag_name,
             :target_commitish,
             :name,
             :body,
             :draft,
             :prerelease,
             :generate_release_notes,
             :make_latest
           ]

    assert Enum.map(projection.output, & &1.name) == [
             :id,
             :tag_name,
             :name,
             :draft,
             :prerelease,
             :target_commitish,
             :author,
             :url,
             :upload_url,
             :tarball_url,
             :zipball_url,
             :created_at,
             :published_at,
             :body
           ]

    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :release
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CreateRelease.name() == "github_release_create"
  end

  test "generated release asset upload action metadata tracks safe content fields" do
    projection = Actions.UploadReleaseAsset.jido_connect_projection()

    assert projection.action_id == "github.release_asset.upload"
    assert projection.label == "Upload release asset"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :upload_url,
             :name,
             :label,
             :content_type,
             :content_base64
           ]

    assert Enum.map(projection.output, & &1.name) == [
             :id,
             :node_id,
             :name,
             :label,
             :state,
             :content_type,
             :size,
             :download_count,
             :url,
             :browser_download_url,
             :created_at,
             :updated_at,
             :uploader
           ]

    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :release_asset
    assert projection.verb == :upload
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.UploadReleaseAsset.name() == "github_release_asset_upload"
  end

  test "generated workflow run rerun action metadata tracks confirmation" do
    projection = Actions.RerunWorkflowRun.jido_connect_projection()

    assert projection.action_id == "github.workflow_run.rerun"
    assert projection.label == "Rerun workflow run"
    assert Enum.map(projection.input, & &1.name) == [:repo, :run_id, :failed_only]

    assert Enum.map(projection.output, & &1.name) == [
             :rerun_requested,
             :repo,
             :run_id,
             :failed_only
           ]

    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :workflow_run
    assert projection.verb == :dispatch
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.RerunWorkflowRun.name() ==
             "github_workflow_run_rerun"
  end

  test "generated workflow run cancel action metadata tracks confirmation" do
    projection = Actions.CancelWorkflowRun.jido_connect_projection()

    assert projection.action_id == "github.workflow_run.cancel"
    assert projection.label == "Cancel workflow run"
    assert Enum.map(projection.input, & &1.name) == [:repo, :run_id]

    assert Enum.map(projection.output, & &1.name) == [
             :cancel_requested,
             :repo,
             :run_id
           ]

    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :workflow_run
    assert projection.verb == :cancel
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.CancelWorkflowRun.name() ==
             "github_workflow_run_cancel"
  end

  test "generated workflow dispatch action metadata tracks ref and typed inputs" do
    projection = Actions.DispatchWorkflow.jido_connect_projection()

    assert projection.action_id == "github.workflow.dispatch"
    assert projection.label == "Dispatch workflow"
    assert Enum.map(projection.input, & &1.name) == [:repo, :workflow, :ref, :inputs]
    assert Enum.map(projection.output, & &1.name) == [:dispatched, :repo, :workflow, :ref]
    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :workflow
    assert projection.verb == :dispatch
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.DispatchWorkflow.name() == "github_workflow_dispatch"
  end

  test "generated get pull request action metadata tracks detail fields" do
    projection = Actions.GetPullRequest.jido_connect_projection()

    assert projection.action_id == "github.pull_request.get"
    assert projection.label == "Get pull request"
    assert Enum.map(projection.input, & &1.name) == [:repo, :pull_number]
    assert Enum.map(projection.output, & &1.name) == [:pull_request]
    assert projection.risk == :read
    assert projection.resource == :pull_request
    assert projection.verb == :get
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.GetPullRequest.name() == "github_pull_request_get"
  end

  test "generated pull request file list action metadata tracks pagination fields" do
    projection = Actions.ListPullRequestFiles.jido_connect_projection()

    assert projection.action_id == "github.pull_request_file.list"
    assert projection.label == "List pull request files"
    assert Enum.map(projection.input, & &1.name) == [:repo, :pull_number, :page, :per_page]
    assert Enum.map(projection.output, & &1.name) == [:files]
    assert projection.risk == :read
    assert projection.resource == :pull_request_file
    assert projection.verb == :list
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.ListPullRequestFiles.name() ==
             "github_pull_request_file_list"
  end

  test "generated create pull request action metadata tracks creation fields" do
    projection = Actions.CreatePullRequest.jido_connect_projection()

    assert projection.action_id == "github.pull_request.create"
    assert projection.label == "Create pull request"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :title,
             :body,
             :head,
             :base,
             :draft,
             :maintainer_can_modify,
             :risk,
             :confirmation
           ]

    assert Enum.map(projection.output, & &1.name) == [:number, :url, :title, :state]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :pull_request
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.CreatePullRequest.name() == "github_pull_request_create"
  end

  test "generated update pull request action metadata tracks editable fields" do
    projection = Actions.UpdatePullRequest.jido_connect_projection()

    assert projection.action_id == "github.pull_request.update"
    assert projection.label == "Update pull request"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :pull_number,
             :title,
             :body,
             :base,
             :state,
             :maintainer_can_modify,
             :draft
           ]

    assert Enum.map(projection.output, & &1.name) == [:number, :url, :title, :state]
    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :pull_request
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.UpdatePullRequest.name() == "github_pull_request_update"
  end

  test "generated request pull request reviewers action metadata tracks reviewer fields" do
    projection = Actions.RequestPullRequestReviewers.jido_connect_projection()

    assert projection.action_id == "github.pull_request.reviewers.request"
    assert projection.label == "Request pull request reviewers"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :pull_number,
             :reviewers,
             :team_reviewers
           ]

    assert Enum.map(projection.output, & &1.name) == [
             :number,
             :url,
             :title,
             :state,
             :requested_reviewers,
             :requested_teams
           ]

    assert projection.risk == :write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :pull_request
    assert projection.verb == :update
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.RequestPullRequestReviewers.name() ==
             "github_pull_request_reviewers_request"
  end

  test "generated create pull request review comment action metadata tracks diff fields" do
    projection =
      Actions.CreatePullRequestReviewComment.jido_connect_projection()

    assert projection.action_id == "github.pull_request.review_comment.create"
    assert projection.label == "Create pull request review comment"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :pull_number,
             :body,
             :commit_id,
             :path,
             :position,
             :line,
             :side,
             :start_line,
             :start_side
           ]

    assert Enum.map(projection.output, & &1.name) == [
             :id,
             :url,
             :body,
             :path,
             :position,
             :line,
             :side,
             :start_line,
             :start_side
           ]

    assert projection.data_classification == :message_content
    assert projection.risk == :external_write
    assert projection.confirmation == :required_for_ai
    assert projection.resource == :pull_request_review_comment
    assert projection.verb == :create
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver

    assert Actions.CreatePullRequestReviewComment.name() ==
             "github_pull_request_review_comment_create"
  end

  test "generated merge pull request action metadata tracks merge guard fields" do
    projection = Actions.MergePullRequest.jido_connect_projection()

    assert projection.action_id == "github.pull_request.merge"
    assert projection.label == "Merge pull request"

    assert Enum.map(projection.input, & &1.name) == [
             :repo,
             :pull_number,
             :merge_method,
             :commit_title,
             :commit_message,
             :sha
           ]

    assert Enum.map(projection.output, & &1.name) == [:sha, :merged, :message]
    assert projection.risk == :write
    assert projection.confirmation == :always
    assert projection.resource == :pull_request
    assert projection.verb == :merge
    assert projection.policies == [:repo_access]
    assert projection.auth_profiles == [:user, :installation]
    assert projection.scope_resolver == Jido.Connect.GitHub.ScopeResolver
    assert Actions.MergePullRequest.name() == "github_pull_request_merge"
  end
end
