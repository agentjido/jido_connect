defmodule JidoConnectGithub.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.GitHub.AccountSetup do
  end

  public_api Jido.Connect.GitHub.AppAuth do
    @function app_jwt: 0
    @function app_jwt: 1
    @function installation_credential_lease: 2
    @function installation_credential_lease: 3
    @function installation_token: 1
    @function installation_token: 2
    @function list_installations: 0
    @function list_installations: 1
    @function repo_installation: 2
    @function repo_installation: 3
  end

  public_api Jido.Connect.GitHub.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec full() :: Jido.Connect.Catalog.Pack.t()
    @spec issues_manage() :: Jido.Connect.Catalog.Pack.t()
    @spec issues_read() :: Jido.Connect.Catalog.Pack.t()
    @spec read_only() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.GitHub.Client.Account do
    @function get_rate_limit: 1
    @function get_user: 1
    @function list_user_installation_repositories: 3
    @function list_user_installations: 2
  end

  public_api Jido.Connect.GitHub.Client.Actions do
    @function cancel_workflow_run: 3
    @function dispatch_workflow: 4
    @function list_workflow_run_jobs: 2
    @function list_workflow_runs: 2
    @function rerun_workflow_run: 4
  end

  public_api Jido.Connect.GitHub.Client.Contents do
    @function read_file: 4
    @function update_file: 4
  end

  public_api Jido.Connect.GitHub.Client.Evidence do
    @function list_check_runs: 2
    @function list_pull_request_requested_reviewers: 3
    @function list_pull_request_reviews: 2
  end

  public_api Jido.Connect.GitHub.Client.GitObjects do
    @function get_blob: 3
    @function get_commit: 3
    @function get_tree: 4
  end

  public_api Jido.Connect.GitHub.Client.Identity do
    @function fetch_authenticated_user: 1
  end

  public_api Jido.Connect.GitHub.Client.Installations do
    @function fetch_installation: 2
  end

  public_api Jido.Connect.GitHub.Client.Issues do
    @function add_issue_labels: 4
    @function assign_issue: 4
    @function close_issue: 3
    @function create_issue: 3
    @function create_issue_comment: 4
    @function list_issue_comments: 2
    @function list_issues: 3
    @function list_issues_page: 2
    @function list_new_issues: 3
    @function remove_issue_label: 4
    @function update_issue: 4
  end

  public_api Jido.Connect.GitHub.Client.Normalizer do
    @function aggregate_ci_status: 1
    @function compact_file_content: 1
    @function decoded_file_content: 3
    @function normalize_assigned_issue: 1
    @function normalize_authenticated_user: 1
    @function normalize_branch: 1
    @function normalize_branch_commit: 1
    @function normalize_check_run: 1
    @function normalize_check_run_app: 1
    @function normalize_ci_status: 2
    @function normalize_comment: 1
    @function normalize_commit: 1
    @function normalize_commit_actor: 2
    @function normalize_commit_parents: 1
    @function normalize_comparison: 1
    @function normalize_comparison_commits: 1
    @function normalize_comparison_files: 1
    @function normalize_file_content: 1
    @function normalize_file_update: 1
    @function normalize_git_tree_entry: 1
    @function normalize_issue: 1
    @function normalize_issue_context: 1
    @function normalize_labels: 1
    @function normalize_milestone: 1
    @function normalize_pull_request: 1
    @function normalize_pull_request_details: 1
    @function normalize_pull_request_file: 1
    @function normalize_pull_request_merge: 1
    @function normalize_pull_request_ref: 1
    @function normalize_pull_request_ref_repo: 1
    @function normalize_pull_request_review: 1
    @function normalize_pull_request_review_comment: 1
    @function normalize_pull_request_reviewers: 1
    @function normalize_pull_request_search_result: 1
    @function normalize_rate: 1
    @function normalize_rate_resources: 1
    @function normalize_ref: 1
    @function normalize_ref_object: 1
    @function normalize_release: 1
    @function normalize_release_asset: 1
    @function normalize_repository: 1
    @function normalize_repository_owner: 1
    @function normalize_search_issue: 1
    @function normalize_search_repository: 1
    @function normalize_tag: 1
    @function normalize_team: 1
    @function normalize_teams: 1
    @function normalize_user: 1
    @function normalize_user_installation: 1
    @function normalize_users: 1
    @function normalize_workflow_run: 1
    @function normalize_workflow_run_job: 1
    @function normalize_workflow_run_step: 1
    @function normalize_workflow_run_steps: 1
    @function search_issue_type: 1
    @function strip_base64_whitespace: 1
    @function text_content?: 1
  end

  public_api Jido.Connect.GitHub.Client.Params do
    @function branch_list_params: 1
    @function branch_source_sha: 3
    @function char_unreserved?: 1
    @function commit_list_params: 1
    @function compare_refs_params: 1
    @function decode_release_asset_content: 1
    @function encode_path: 1
    @function encode_ref: 1
    @function file_content_params: 1
    @function file_update_payload: 1
    @function git_ref_path: 1
    @function issue_comment_list_params: 1
    @function pull_request_file_list_params: 1
    @function pull_request_list_params: 1
    @function ref_already_exists?: 1
    @function release_asset_upload_params: 1
    @function release_asset_upload_url: 1
    @function release_list_params: 1
    @function repository_list_params: 1
    @function repository_list_request: 1
    @function search_issue_params: 1
    @function search_repository_params: 1
    @function updated_pull_request_query: 2
    @function workflow_run_job_list_params: 1
    @function workflow_run_list_params: 1
    @function workflow_run_list_request: 2
    @function workflow_run_rerun_url: 3
  end

  public_api Jido.Connect.GitHub.Client.PullRequests do
    @function create_pull_request: 3
    @function create_pull_request_review_comment: 4
    @function get_pull_request: 3
    @function list_pull_request_files: 2
    @function list_pull_requests: 2
    @function list_updated_pull_requests: 3
    @function merge_pull_request: 4
    @function request_pull_request_reviewers: 4
    @function update_pull_request: 4
  end

  public_api Jido.Connect.GitHub.Client.Releases do
    @function create_release: 3
    @function list_releases: 2
    @function upload_release_asset: 3
  end

  public_api Jido.Connect.GitHub.Client.Repositories do
    @function compare_refs: 2
    @function create_branch: 3
    @function get_repository: 3
    @function list_branches: 2
    @function list_commits: 2
    @function list_repositories: 2
  end

  public_api Jido.Connect.GitHub.Client.Response do
    @function handle_branch_list_response: 1
    @function handle_check_run_list_response: 1
    @function handle_comment_list_response: 1
    @function handle_comment_response: 1
    @function handle_commit_list_response: 1
    @function handle_commit_response: 1
    @function handle_compare_refs_response: 1
    @function handle_error_response: 1
    @function handle_file_content_response: 1
    @function handle_file_update_response: 1
    @function handle_git_blob_response: 1
    @function handle_git_tree_response: 1
    @function handle_issue_assignment_response: 1
    @function handle_issue_context_response: 1
    @function handle_issue_response: 1
    @function handle_label_list_response: 1
    @function handle_list_response: 1
    @function handle_map_response: 1
    @function handle_pull_request_file_list_response: 1
    @function handle_pull_request_list_response: 1
    @function handle_pull_request_merge_response: 1
    @function handle_pull_request_requested_reviewer_response: 1
    @function handle_pull_request_response: 1
    @function handle_pull_request_review_comment_response: 1
    @function handle_pull_request_review_list_response: 1
    @function handle_pull_request_reviewers_response: 1
    @function handle_rate_limit_response: 1
    @function handle_ref_create_response: 1
    @function handle_ref_fetch_response: 1
    @function handle_release_asset_response: 1
    @function handle_release_list_response: 1
    @function handle_release_response: 1
    @function handle_repository_list_response: 1
    @function handle_repository_response: 1
    @function handle_search_issue_response: 1
    @function handle_search_repository_response: 1
    @function handle_tag_list_response: 1
    @function handle_updated_pull_request_list_response: 1
    @function handle_user_installation_list_response: 1
    @function handle_user_repository_list_response: 1
    @function handle_user_response: 1
    @function handle_workflow_dispatch_response: 1
    @function handle_workflow_run_cancel_response: 1
    @function handle_workflow_run_job_list_response: 1
    @function handle_workflow_run_list_response: 1
    @function handle_workflow_run_rerun_response: 1
  end

  public_api Jido.Connect.GitHub.Client.Search do
    @function search_issues: 2
    @function search_repositories: 2
  end

  public_api Jido.Connect.GitHub.Client.Transport do
    @function with_request_options: 2
    @spec base_url() :: String.t()
    @spec handle_error_response(term()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.GitHub.Client do
    @function add_issue_labels: 4
    @function assign_issue: 4
    @function cancel_workflow_run: 3
    @function close_issue: 3
    @function compare_refs: 2
    @function create_branch: 3
    @function create_issue: 3
    @function create_issue_comment: 4
    @function create_pull_request: 3
    @function create_pull_request_review_comment: 4
    @function create_release: 3
    @function dispatch_workflow: 4
    @function fetch_authenticated_user: 1
    @function fetch_installation: 2
    @function get_blob: 3
    @function get_commit: 3
    @function get_pull_request: 3
    @function get_rate_limit: 1
    @function get_repository: 3
    @function get_tree: 4
    @function get_user: 1
    @function list_branches: 2
    @function list_check_runs: 2
    @function list_commits: 2
    @function list_issue_comments: 2
    @function list_issues: 3
    @function list_issues_page: 2
    @function list_new_issues: 3
    @function list_pull_request_files: 2
    @function list_pull_request_requested_reviewers: 3
    @function list_pull_request_reviews: 2
    @function list_pull_requests: 2
    @function list_releases: 2
    @function list_repositories: 2
    @function list_updated_pull_requests: 3
    @function list_user_installation_repositories: 3
    @function list_user_installations: 2
    @function list_workflow_run_jobs: 2
    @function list_workflow_runs: 2
    @function merge_pull_request: 4
    @function read_file: 4
    @function remove_issue_label: 4
    @function request_pull_request_reviewers: 4
    @function rerun_workflow_run: 4
    @function search_issues: 2
    @function search_repositories: 2
    @function update_file: 4
    @function update_issue: 4
    @function update_pull_request: 4
    @function upload_release_asset: 3
  end

  public_api Jido.Connect.GitHub.Connections do
    @function github_app_user_connection: 2
    @function installation_connection: 2
    @function org_installation_connection: 2
    @function user_connection: 1
    @function user_connection: 2
    @function user_installation_connection: 2
  end

  public_api Jido.Connect.GitHub.Handlers.Triggers.PullRequestWebhook do
    @function run: 2
  end

  public_api Jido.Connect.GitHub.OAuth do
    @function authorize_url: 1
    @function exchange_code: 1
    @function exchange_code: 2
    @function poll_device_authorization: 2
    @function refresh_token: 2
    @function revoke_token: 1
    @function revoke_token: 2
    @function start_device_authorization: 1
  end

  public_api Jido.Connect.GitHub.Webhook do
    @function duplicate?: 2
    @function normalize_signal: 1
    @function normalize_signal: 2
    @function parse_headers: 1
    @function verify_delivery: 3
    @function verify_delivery: 4
    @function verify_request: 3
    @function verify_signature: 3
  end

  public_api Jido.Connect.GitHub do
    @function full_pack: 0
    @function issues_manage_pack: 0
    @function issues_read_pack: 0
    @function readonly_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end

  public_api Mix.Tasks.Jido.Connect.Github.App.Convert do
  end

  public_api Mix.Tasks.Jido.Connect.Github.App.Manifest do
  end

  public_api Mix.Tasks.Jido.Connect.Github.Ngrok do
  end
end
