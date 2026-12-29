defmodule Jido.Connect.GitHub.SensorsAndPluginTest do
  use ExUnit.Case, async: true

  import Jido.Connect.GitHub.TestSupport.ActionRuntime

  alias Jido.Connect.GitHub
  alias Jido.Connect.GitHub.Actions
  alias Jido.Connect.GitHub.Sensors.NewIssues
  alias Jido.Connect.GitHub.Sensors.UpdatedPullRequests
  alias Jido.Connect.GitHub.Sensors.WorkflowRunUpdates
  alias Jido.Connect

  test "generated poll sensor initializes and emits Jido signals on tick" do
    {context, lease} = context_and_lease()

    assert {:ok, state, [{:schedule, 300_000}]} =
             NewIssues.init(%{repo: "org/repo"}, %{
               integration_context: context,
               credential_lease: lease
             })

    assert {:ok, _state, [{:emit, signal}, {:schedule, 300_000}]} =
             NewIssues.handle_event(:tick, state)

    assert %Jido.Signal{} = signal
    assert signal.type == "github.issue.new"
    assert signal.source == "/jido/connect/github"
    assert signal.data.issue_number == 3
  end

  test "pull request update poll advances checkpoint and skips checkpoint duplicates" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              signals: [
                %{
                  repo: "org/repo",
                  pull_number: 8,
                  title: "Eighth",
                  state: "open",
                  updated_at: "2026-04-29T10:02:00Z"
                }
              ],
              checkpoint: "2026-04-29T10:02:00Z"
            }} =
             Connect.poll(
               Jido.Connect.GitHub.integration(),
               "github.pull_request.updated",
               %{repo: "org/repo"},
               %{
                 context: context,
                 credential_lease: lease,
                 checkpoint: "2026-04-29T10:00:00Z"
               }
             )
  end

  test "generated pull request update sensor continues checkpoint between ticks" do
    {context, lease} = context_and_lease()

    assert {:ok, state, [{:schedule, 300_000}]} =
             UpdatedPullRequests.init(%{repo: "org/repo"}, %{
               integration_context: context,
               credential_lease: lease
             })

    assert {:ok, state, [{:emit, signal}, {:schedule, 300_000}]} =
             UpdatedPullRequests.handle_event(:tick, state)

    assert signal.type == "github.pull_request.updated"
    assert signal.data.pull_number == 7
    assert state.checkpoint == "2026-04-29T10:00:00Z"

    assert {:ok, state, [{:emit, next_signal}, {:schedule, 300_000}]} =
             UpdatedPullRequests.handle_event(:tick, state)

    assert next_signal.data.pull_number == 8
    assert state.checkpoint == "2026-04-29T10:02:00Z"
  end

  test "workflow run update poll emits updates and completions since checkpoint" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              signals: [
                %{
                  repo: "org/repo",
                  workflow_run_id: 32,
                  workflow_run_number: 19,
                  workflow_name: "CI",
                  action: "completed",
                  status: "completed",
                  conclusion: "failure",
                  ci_status: "failure",
                  failure: true,
                  branch: "main",
                  updated_at: "2026-04-29T10:03:00Z"
                }
              ],
              checkpoint: "2026-04-29T10:03:00Z"
            }} =
             Connect.poll(
               Jido.Connect.GitHub.integration(),
               "github.workflow_run.updated",
               %{repo: "org/repo"},
               %{
                 context: context,
                 credential_lease: lease,
                 checkpoint: "2026-04-29T10:00:00Z"
               }
             )
  end

  test "generated workflow run update sensor continues checkpoint between ticks" do
    {context, lease} = context_and_lease()

    assert {:ok, state, [{:schedule, 300_000}]} =
             WorkflowRunUpdates.init(%{repo: "org/repo"}, %{
               integration_context: context,
               credential_lease: lease
             })

    assert {:ok, state, [{:emit, signal}, {:schedule, 300_000}]} =
             WorkflowRunUpdates.handle_event(:tick, state)

    assert signal.type == "github.workflow_run.updated"
    assert signal.data.workflow_run_id == 31
    assert signal.data.action == "updated"
    assert signal.data.ci_status == "in_progress"
    assert state.checkpoint == "2026-04-29T10:00:00Z"

    assert {:ok, state, [{:emit, next_signal}, {:schedule, 300_000}]} =
             WorkflowRunUpdates.handle_event(:tick, state)

    assert next_signal.data.workflow_run_id == 32
    assert next_signal.data.action == "completed"
    assert next_signal.data.failure == true
    assert state.checkpoint == "2026-04-29T10:03:00Z"
  end

  test "generated plugin lists and filters generated actions" do
    spec = Jido.Connect.GitHub.Plugin.plugin_spec(%{})

    assert spec.actions == [
             Actions.GetUser,
             Actions.ListUserInstallations,
             Actions.ListUserInstallationRepositories,
             Actions.GetRateLimit,
             Actions.ListRepositories,
             Actions.SearchRepositories,
             Actions.ListInstallationRepositories,
             Actions.GetRepository,
             Actions.ListBranches,
             Actions.CreateBranch,
             Actions.ListCommits,
             Actions.CompareRefs,
             Actions.ReadFile,
             Actions.UpdateFile,
             Actions.ListIssues,
             Actions.CreateIssue,
             Actions.AddIssueLabels,
             Actions.RemoveIssueLabel,
             Actions.AssignIssue,
             Actions.ListPullRequests,
             Actions.SearchIssues,
             Actions.ListWorkflowRuns,
             Actions.ListReleases,
             Actions.CreateRelease,
             Actions.UploadReleaseAsset,
             Actions.ListWorkflowRunJobs,
             Actions.RerunWorkflowRun,
             Actions.CancelWorkflowRun,
             Actions.DispatchWorkflow,
             Actions.GetPullRequest,
             Actions.ListPullRequestFiles,
             Actions.CreatePullRequest,
             Actions.UpdatePullRequest,
             Actions.RequestPullRequestReviewers,
             Actions.CreatePullRequestReviewComment,
             Actions.MergePullRequest,
             Actions.ListPullRequestReviews,
             Actions.ListPullRequestRequestedReviewers,
             Actions.ListCheckRuns,
             Actions.GetCommit,
             Actions.GetGitTree,
             Actions.GetGitBlob,
             Actions.UpdateIssue,
             Actions.CreateIssueComment,
             Actions.ListIssueComments
           ]

    filtered =
      Jido.Connect.GitHub.Plugin.plugin_spec(%{
        allowed_actions: ["github.issue.list"]
      })

    assert filtered.actions == [Actions.ListIssues]
  end

  test "generated plugin reports basic tool availability" do
    available_tools =
      Jido.Connect.GitHub.Plugin.tool_availability(%{
        connection: elem(context_and_lease(), 0).connection
      })

    list_available = availability_for(available_tools, "github.repo.list")
    assert list_available.state == :available

    missing_scope_tools =
      Jido.Connect.GitHub.Plugin.tool_availability(%{
        connection: %{elem(context_and_lease(), 0).connection | scopes: []}
      })

    missing_scopes = availability_for(missing_scope_tools, "github.issue.list")
    assert missing_scopes.state == :missing_scopes
    assert missing_scopes.missing_scopes == ["repo"]

    installation_tools =
      Jido.Connect.GitHub.Plugin.tool_availability(%{
        connection:
          elem(
            context_and_lease(profile: :installation, scopes: ["metadata:read"]),
            0
          ).connection
      })

    installation_missing_scopes = availability_for(installation_tools, "github.issue.list")
    assert installation_missing_scopes.state == :missing_scopes
    assert installation_missing_scopes.missing_scopes == ["issues:read"]

    workflow_installation_missing_scopes =
      availability_for(installation_tools, "github.workflow_run.list")

    assert workflow_installation_missing_scopes.state == :missing_scopes
    assert workflow_installation_missing_scopes.missing_scopes == ["actions:read"]

    workflow_job_installation_missing_scopes =
      availability_for(installation_tools, "github.workflow_run.job.list")

    assert workflow_job_installation_missing_scopes.state == :missing_scopes
    assert workflow_job_installation_missing_scopes.missing_scopes == ["actions:read"]

    release_installation_missing_scopes =
      availability_for(installation_tools, "github.release.list")

    assert release_installation_missing_scopes.state == :missing_scopes
    assert release_installation_missing_scopes.missing_scopes == ["contents:read"]

    create_release_installation_missing_scopes =
      availability_for(installation_tools, "github.release.create")

    assert create_release_installation_missing_scopes.state == :missing_scopes
    assert create_release_installation_missing_scopes.missing_scopes == ["contents:write"]

    upload_release_asset_installation_missing_scopes =
      availability_for(installation_tools, "github.release_asset.upload")

    assert upload_release_asset_installation_missing_scopes.state == :missing_scopes
    assert upload_release_asset_installation_missing_scopes.missing_scopes == ["contents:write"]

    workflow_rerun_installation_missing_scopes =
      availability_for(installation_tools, "github.workflow_run.rerun")

    assert workflow_rerun_installation_missing_scopes.state == :missing_scopes
    assert workflow_rerun_installation_missing_scopes.missing_scopes == ["actions:write"]

    workflow_cancel_installation_missing_scopes =
      availability_for(installation_tools, "github.workflow_run.cancel")

    assert workflow_cancel_installation_missing_scopes.state == :missing_scopes
    assert workflow_cancel_installation_missing_scopes.missing_scopes == ["actions:write"]

    workflow_dispatch_installation_missing_scopes =
      availability_for(installation_tools, "github.workflow.dispatch")

    assert workflow_dispatch_installation_missing_scopes.state == :missing_scopes
    assert workflow_dispatch_installation_missing_scopes.missing_scopes == ["actions:write"]

    [disabled | _] =
      GitHub.Plugin.tool_availability(%{
        allowed_actions: []
      })

    assert disabled.state == :disabled_by_policy

    [required | _] = Jido.Connect.GitHub.Plugin.tool_availability(%{})
    assert required.state == :connection_required
  end
end
