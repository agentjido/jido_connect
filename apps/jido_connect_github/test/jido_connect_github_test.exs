defmodule Jido.Connect.GitHubTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.GitHub.Actions
  alias Jido.Connect.GitHub.Sensors.NewIssues
  alias Jido.Connect.GitHub.Sensors.PullRequestWebhook
  alias Jido.Connect.GitHub.Sensors.UpdatedPullRequests
  alias Jido.Connect.GitHub.Sensors.WorkflowRunUpdates
  alias Jido.Connect

  test "GitHub integration declares first actions and poll trigger" do
    spec = Jido.Connect.GitHub.integration()

    assert spec.id == :github
    assert spec.package == :jido_connect_github
    assert spec.status == :available
    assert :issues in spec.tags
    assert [%{id: :repo_access, decision: :allow_operation}] = spec.policies
    assert {:user, :oauth2} in Enum.map(spec.auth_profiles, &{&1.id, &1.kind})
    assert {:installation, :app_installation} in Enum.map(spec.auth_profiles, &{&1.id, &1.kind})

    assert Enum.find(spec.auth_profiles, &(&1.id == :installation)).setup ==
             :github_app_installation

    assert {:ok,
            %{
              id: "github.repo.list",
              resource: :repository,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.repo.list")

    assert {:ok,
            %{
              id: "github.installation_repository.list",
              resource: :repository,
              verb: :list,
              mutation?: false,
              auth_profiles: [:installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.installation_repository.list")

    assert {:ok,
            %{
              id: "github.repo.get",
              resource: :repository,
              verb: :get,
              mutation?: false,
              auth_profiles: [:user, :installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.repo.get")

    assert {:ok,
            %{
              id: "github.branch.list",
              resource: :branch,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.branch.list")

    assert {:ok,
            %{
              id: "github.branch.create",
              resource: :branch,
              verb: :create,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.branch.create")

    assert {:ok,
            %{
              id: "github.ref.compare",
              resource: :ref,
              verb: :get,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.ref.compare")

    assert {:ok,
            %{
              id: "github.file.read",
              resource: :file,
              verb: :read,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.file.read")

    assert {:ok,
            %{
              id: "github.file.update",
              resource: :file,
              verb: :update,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.file.update")

    assert {:ok,
            %{
              id: "github.issue.list",
              resource: :issue,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.issue.list")

    assert {:ok, %{id: "github.issue.create", mutation?: true, confirmation: :required_for_ai}} =
             Connect.action(spec, "github.issue.create")

    assert {:ok,
            %{
              id: "github.issue.label.add",
              resource: :issue,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue.label.add")

    assert {:ok,
            %{
              id: "github.issue.label.remove",
              resource: :issue,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue.label.remove")

    assert {:ok,
            %{
              id: "github.issue.assign",
              resource: :issue,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue.assign")

    assert {:ok,
            %{
              id: "github.pull_request.list",
              resource: :pull_request,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.pull_request.list")

    assert {:ok,
            %{
              id: "github.pull_request_file.list",
              resource: :pull_request_file,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.pull_request_file.list")

    assert {:ok,
            %{
              id: "github.issue.search",
              resource: :issue,
              verb: :search,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.issue.search")

    assert {:ok,
            %{
              id: "github.workflow_run.list",
              resource: :workflow_run,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.workflow_run.list")

    assert {:ok,
            %{
              id: "github.release.list",
              resource: :release,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.release.list")

    assert {:ok,
            %{
              id: "github.release.create",
              resource: :release,
              verb: :create,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.release.create")

    assert {:ok,
            %{
              id: "github.release_asset.upload",
              resource: :release_asset,
              verb: :upload,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.release_asset.upload")

    assert {:ok,
            %{
              id: "github.workflow_run.job.list",
              resource: :workflow_run_job,
              verb: :list,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.workflow_run.job.list")

    assert {:ok,
            %{
              id: "github.workflow_run.rerun",
              resource: :workflow_run,
              verb: :dispatch,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.workflow_run.rerun")

    assert {:ok,
            %{
              id: "github.workflow_run.cancel",
              resource: :workflow_run,
              verb: :cancel,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.workflow_run.cancel")

    assert {:ok,
            %{
              id: "github.workflow.dispatch",
              resource: :workflow,
              verb: :dispatch,
              mutation?: true,
              confirmation: :always,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.workflow.dispatch")

    assert {:ok,
            %{
              id: "github.pull_request.get",
              resource: :pull_request,
              verb: :get,
              mutation?: false,
              auth_profiles: [:user, :installation],
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.action(spec, "github.pull_request.get")

    assert {:ok,
            %{
              id: "github.pull_request.create",
              resource: :pull_request,
              verb: :create,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.pull_request.create")

    assert {:ok,
            %{
              id: "github.pull_request.update",
              resource: :pull_request,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.pull_request.update")

    assert {:ok,
            %{
              id: "github.pull_request.reviewers.request",
              resource: :pull_request,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.pull_request.reviewers.request")

    assert {:ok,
            %{
              id: "github.pull_request.review_comment.create",
              resource: :pull_request_review_comment,
              verb: :create,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.pull_request.review_comment.create")

    assert {:ok,
            %{
              id: "github.pull_request.merge",
              resource: :pull_request,
              verb: :merge,
              mutation?: true,
              confirmation: :always,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.pull_request.merge")

    assert {:ok,
            %{
              id: "github.issue.update",
              resource: :issue,
              verb: :update,
              mutation?: true,
              confirmation: :required_for_ai,
              policies: [:repo_access],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue.update")

    assert {:ok,
            %{
              id: "github.issue_comment.create",
              resource: :comment,
              verb: :create,
              mutation?: true,
              confirmation: :required_for_ai,
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue_comment.create")

    assert {:ok,
            %{
              id: "github.issue_comment.list",
              resource: :comment,
              verb: :list,
              mutation?: false,
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} = Connect.action(spec, "github.issue_comment.list")

    assert {:ok,
            %{
              id: "github.issue.new",
              kind: :poll,
              checkpoint: :updated_at,
              auth_profiles: [:user, :installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.trigger(spec, "github.issue.new")

    assert {:ok,
            %{
              id: "github.pull_request.updated",
              kind: :poll,
              checkpoint: :updated_at,
              dedupe: %{key: [:repo, :pull_number, :updated_at]},
              auth_profiles: [:user, :installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.trigger(spec, "github.pull_request.updated")

    assert {:ok,
            %{
              id: "github.workflow_run.updated",
              kind: :poll,
              checkpoint: :updated_at,
              dedupe: %{key: [:repo, :workflow_run_id, :updated_at]},
              auth_profiles: [:user, :installation],
              scope_resolver: Jido.Connect.GitHub.ScopeResolver
            }} =
             Connect.trigger(spec, "github.workflow_run.updated")

    assert {:ok,
            %{
              kind: :webhook,
              verification: %{signature_header: "x-hub-signature-256"},
              dedupe: %{key: [:delivery_id]}
            }} = Connect.trigger(spec, "github.webhook.pull_request")
  end

  test "GitHub catalog entry exposes setup, auth, and runtime capabilities" do
    entry = Connect.Catalog.entry(Jido.Connect.GitHub)
    features = entry.capabilities |> Enum.map(& &1.feature) |> MapSet.new()

    assert entry.package == :jido_connect_github
    assert entry.tags == [:source_control, :issues, :developer_tools]
    assert [%{id: :repo_access}] = entry.policies
    assert MapSet.subset?(MapSet.new([:oauth2, :app_installation]), features)
    assert MapSet.member?(features, :generated_jido_actions)
    assert MapSet.member?(features, :polling)
    assert MapSet.member?(features, :github_app_manifest)
    assert MapSet.member?(features, :webhook_verification)
  end

  test "GitHub integration compiles Jido action, sensor, and plugin modules" do
    assert Application.get_env(:jido_connect_github, :jido_connect_providers) == [
             Jido.Connect.GitHub
           ]

    assert Jido.Connect.GitHub.jido_action_modules() == [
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

    assert Jido.Connect.GitHub.jido_sensor_modules() == [
             NewIssues,
             UpdatedPullRequests,
             WorkflowRunUpdates,
             PullRequestWebhook
           ]

    assert Jido.Connect.GitHub.jido_plugin_module() == Jido.Connect.GitHub.Plugin

    assert %Connect.Catalog.Manifest{
             id: :github,
             package: :jido_connect_github,
             generated_modules: %{
               actions: [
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
               ],
               sensors: [
                 NewIssues,
                 UpdatedPullRequests,
                 WorkflowRunUpdates,
                 PullRequestWebhook
               ],
               plugin: Jido.Connect.GitHub.Plugin
             }
           } = Jido.Connect.GitHub.jido_connect_manifest()

    assert {:module, Actions.ListIssues} =
             Code.ensure_loaded(Actions.ListIssues)

    assert {:module, Actions.ListRepositories} =
             Code.ensure_loaded(Actions.ListRepositories)

    assert {:module, Actions.SearchRepositories} =
             Code.ensure_loaded(Actions.SearchRepositories)

    assert {:module, Actions.ListInstallationRepositories} =
             Code.ensure_loaded(Actions.ListInstallationRepositories)

    assert {:module, Actions.GetRepository} =
             Code.ensure_loaded(Actions.GetRepository)

    assert {:module, Actions.ListBranches} =
             Code.ensure_loaded(Actions.ListBranches)

    assert {:module, Actions.ListCommits} =
             Code.ensure_loaded(Actions.ListCommits)

    assert {:module, Actions.CompareRefs} =
             Code.ensure_loaded(Actions.CompareRefs)

    assert {:module, Actions.ReadFile} =
             Code.ensure_loaded(Actions.ReadFile)

    assert {:module, Actions.UpdateFile} =
             Code.ensure_loaded(Actions.UpdateFile)

    assert {:module, Actions.AddIssueLabels} =
             Code.ensure_loaded(Actions.AddIssueLabels)

    assert {:module, Actions.RemoveIssueLabel} =
             Code.ensure_loaded(Actions.RemoveIssueLabel)

    assert {:module, Actions.AssignIssue} =
             Code.ensure_loaded(Actions.AssignIssue)

    assert {:module, Actions.CreateIssueComment} =
             Code.ensure_loaded(Actions.CreateIssueComment)

    assert {:module, Actions.ListIssueComments} =
             Code.ensure_loaded(Actions.ListIssueComments)

    assert {:module, Actions.ListPullRequests} =
             Code.ensure_loaded(Actions.ListPullRequests)

    assert {:module, Actions.SearchIssues} =
             Code.ensure_loaded(Actions.SearchIssues)

    assert {:module, Actions.ListWorkflowRuns} =
             Code.ensure_loaded(Actions.ListWorkflowRuns)

    assert {:module, Actions.ListReleases} =
             Code.ensure_loaded(Actions.ListReleases)

    assert {:module, Actions.CreateRelease} =
             Code.ensure_loaded(Actions.CreateRelease)

    assert {:module, Actions.ListWorkflowRunJobs} =
             Code.ensure_loaded(Actions.ListWorkflowRunJobs)

    assert {:module, Actions.DispatchWorkflow} =
             Code.ensure_loaded(Actions.DispatchWorkflow)

    assert {:module, Actions.GetPullRequest} =
             Code.ensure_loaded(Actions.GetPullRequest)

    assert {:module, Actions.ListPullRequestFiles} =
             Code.ensure_loaded(Actions.ListPullRequestFiles)

    assert {:module, Actions.CreatePullRequest} =
             Code.ensure_loaded(Actions.CreatePullRequest)

    assert {:module, Actions.UpdatePullRequest} =
             Code.ensure_loaded(Actions.UpdatePullRequest)

    assert {:module, Actions.RequestPullRequestReviewers} =
             Code.ensure_loaded(Actions.RequestPullRequestReviewers)

    assert {:module, Actions.CreatePullRequestReviewComment} =
             Code.ensure_loaded(Actions.CreatePullRequestReviewComment)

    assert {:module, Actions.MergePullRequest} =
             Code.ensure_loaded(Actions.MergePullRequest)

    assert {:module, Actions.UpdateIssue} =
             Code.ensure_loaded(Actions.UpdateIssue)

    assert {:module, NewIssues} =
             Code.ensure_loaded(NewIssues)

    assert {:module, UpdatedPullRequests} =
             Code.ensure_loaded(UpdatedPullRequests)

    assert {:module, WorkflowRunUpdates} =
             Code.ensure_loaded(WorkflowRunUpdates)

    assert {:module, Jido.Connect.GitHub.Plugin} =
             Code.ensure_loaded(Jido.Connect.GitHub.Plugin)

    assert function_exported?(Actions.ListIssues, :run, 2)
    assert function_exported?(Actions.ListRepositories, :run, 2)
    assert function_exported?(Actions.SearchRepositories, :run, 2)
    assert function_exported?(Actions.ListInstallationRepositories, :run, 2)
    assert function_exported?(Actions.GetRepository, :run, 2)
    assert function_exported?(Actions.ListBranches, :run, 2)
    assert function_exported?(Actions.ListCommits, :run, 2)
    assert function_exported?(Actions.CompareRefs, :run, 2)
    assert function_exported?(Actions.ReadFile, :run, 2)
    assert function_exported?(Actions.UpdateFile, :run, 2)
    assert function_exported?(Actions.AddIssueLabels, :run, 2)
    assert function_exported?(Actions.RemoveIssueLabel, :run, 2)
    assert function_exported?(Actions.AssignIssue, :run, 2)
    assert function_exported?(Actions.ListPullRequests, :run, 2)
    assert function_exported?(Actions.SearchIssues, :run, 2)
    assert function_exported?(Actions.ListWorkflowRuns, :run, 2)
    assert function_exported?(Actions.ListReleases, :run, 2)
    assert function_exported?(Actions.CreateRelease, :run, 2)
    assert function_exported?(Actions.ListWorkflowRunJobs, :run, 2)
    assert function_exported?(Actions.DispatchWorkflow, :run, 2)
    assert function_exported?(Actions.GetPullRequest, :run, 2)
    assert function_exported?(Actions.ListPullRequestFiles, :run, 2)
    assert function_exported?(Actions.CreatePullRequest, :run, 2)
    assert function_exported?(Actions.UpdatePullRequest, :run, 2)
    assert function_exported?(Actions.RequestPullRequestReviewers, :run, 2)
    assert function_exported?(Actions.CreatePullRequestReviewComment, :run, 2)
    assert function_exported?(Actions.MergePullRequest, :run, 2)
    assert function_exported?(Actions.UpdateIssue, :run, 2)
    assert function_exported?(Actions.CreateIssueComment, :run, 2)
    assert function_exported?(Actions.ListIssueComments, :run, 2)
    assert function_exported?(NewIssues, :init, 2)
    assert function_exported?(UpdatedPullRequests, :init, 2)
    assert function_exported?(WorkflowRunUpdates, :init, 2)
    assert function_exported?(Jido.Connect.GitHub.Plugin, :plugin_spec, 1)
  end

  test "the Hozen collection catalog exists and every operation is read only" do
    ids = [
      "github.user.get",
      "github.user_installation.list",
      "github.user_installation_repository.list",
      "github.rate_limit.get",
      "github.repo.search",
      "github.repo.get",
      "github.issue.list",
      "github.pull_request.list",
      "github.pull_request.get",
      "github.pull_request_review.list",
      "github.pull_request_requested_reviewer.list",
      "github.check_run.list",
      "github.workflow_run.list",
      "github.commit.get",
      "github.git_tree.get",
      "github.git_blob.get"
    ]

    assert {:ok, spec} = Connect.spec(Jido.Connect.GitHub)
    actions = Map.new(spec.actions, &{&1.id, &1})

    assert Enum.all?(ids, fn id ->
             match?(%{risk: :read, mutation?: false}, Map.get(actions, id))
           end)
  end
end
