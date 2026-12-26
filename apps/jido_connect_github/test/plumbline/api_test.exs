defmodule JidoConnectGithub.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.GitHub.AccountSetup do
  end

  public_api Jido.Connect.GitHub.AppAuth do
    @function app_jwt: 0
    @function installation_credential_lease: 2
    @function installation_token: 1
    @function list_installations: 0
    @function repo_installation: 2
    @spec app_jwt(keyword()) :: {:error, term()} | {:ok, String.t()}
    @spec installation_credential_lease(integer(), map(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec installation_token(integer(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_installations(keyword()) :: {:error, term()} | {:ok, [map()]}
    @spec repo_installation(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec full() :: Jido.Connect.Catalog.Pack.t()
    @spec issues_manage() :: Jido.Connect.Catalog.Pack.t()
    @spec issues_read() :: Jido.Connect.Catalog.Pack.t()
    @spec read_only() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.GitHub.Client.Account do
    @spec get_rate_limit(String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_user(String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_user_installation_repositories(integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list_user_installations(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Actions do
    @spec cancel_workflow_run(String.t(), integer(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec dispatch_workflow(String.t(), String.t() | integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list_workflow_run_jobs(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_workflow_runs(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec rerun_workflow_run(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Contents do
    @spec read_file(String.t(), String.t(), String.t() | nil, String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update_file(String.t(), String.t(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Evidence do
    @spec list_check_runs(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_pull_request_requested_reviewers(String.t(), integer(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list_pull_request_reviews(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.GitObjects do
    @spec get_blob(String.t(), String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_commit(String.t(), String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_tree(String.t(), String.t(), boolean(), String.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Identity do
    @spec fetch_authenticated_user(String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Installations do
    @spec fetch_installation(integer(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Issues do
    @spec add_issue_labels(String.t(), integer(), [String.t()], String.t()) ::
            {:error, term()} | {:ok, [map()]}
    @spec assign_issue(String.t(), integer(), [String.t()], String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec close_issue(String.t(), integer(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_issue(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_issue_comment(String.t(), integer(), String.t(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list_issue_comments(map(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_issues(String.t(), String.t(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_issues_page(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_new_issues(String.t(), term(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec remove_issue_label(String.t(), integer(), String.t(), String.t()) ::
            {:error, term()} | {:ok, [map()]}
    @spec update_issue(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Normalizer do
    @spec aggregate_ci_status([map()]) :: String.t()
    @spec compact_file_content(map()) :: map()
    @spec decoded_file_content(map(), binary(), binary()) :: {:error, term()} | {:ok, map()}
    @spec normalize_assigned_issue(map()) :: map()
    @spec normalize_authenticated_user(map()) :: map()
    @spec normalize_branch(map()) :: map()
    @spec normalize_branch_commit(term()) :: map() | nil
    @spec normalize_check_run(map()) :: map()
    @spec normalize_check_run_app(term()) :: map() | nil
    @spec normalize_ci_status(term(), term()) :: String.t()
    @spec normalize_comment(map()) :: map()
    @spec normalize_commit(map()) :: map()
    @spec normalize_commit_actor(map() | nil, map() | nil) :: map() | nil
    @spec normalize_commit_parents(term()) :: [map()]
    @spec normalize_comparison(map()) :: map()
    @spec normalize_comparison_commits(term()) :: [map()]
    @spec normalize_comparison_files(term()) :: [map()]
    @spec normalize_file_content(map()) :: {:error, term()} | {:ok, map()}
    @spec normalize_file_update(map()) :: map()
    @spec normalize_git_tree_entry(map()) :: map()
    @spec normalize_issue(map()) :: map()
    @spec normalize_issue_context(map()) :: map()
    @spec normalize_labels(term()) :: [map()]
    @spec normalize_milestone(term()) :: map() | nil
    @spec normalize_pull_request(map()) :: map()
    @spec normalize_pull_request_details(map()) :: map()
    @spec normalize_pull_request_file(map()) :: map()
    @spec normalize_pull_request_merge(map()) :: map()
    @spec normalize_pull_request_ref(term()) :: map() | nil
    @spec normalize_pull_request_ref_repo(term()) :: map() | nil
    @spec normalize_pull_request_review(map()) :: map()
    @spec normalize_pull_request_review_comment(map()) :: map()
    @spec normalize_pull_request_reviewers(map()) :: map()
    @spec normalize_pull_request_search_result(map()) :: map()
    @spec normalize_rate(map()) :: map()
    @spec normalize_rate_resources(map()) :: map()
    @spec normalize_ref(map()) :: map()
    @spec normalize_ref_object(term()) :: map() | nil
    @spec normalize_release(map()) :: map()
    @spec normalize_release_asset(map()) :: map()
    @spec normalize_repository(map()) :: map()
    @spec normalize_repository_owner(term()) :: map() | nil
    @spec normalize_search_issue(map()) :: map()
    @spec normalize_search_repository(map()) :: map()
    @spec normalize_tag(map()) :: map()
    @spec normalize_team(term()) :: map() | nil
    @spec normalize_teams(term()) :: [map()]
    @spec normalize_user(term()) :: map() | nil
    @spec normalize_user_installation(map()) :: map()
    @spec normalize_users(term()) :: [map()]
    @spec normalize_workflow_run(map()) :: map()
    @spec normalize_workflow_run_job(map()) :: map()
    @spec normalize_workflow_run_step(map()) :: map()
    @spec normalize_workflow_run_steps(term()) :: [map()]
    @spec search_issue_type(map()) :: :issue | :pull_request
    @spec strip_base64_whitespace(binary()) :: binary()
    @spec text_content?(binary()) :: boolean()
  end

  public_api Jido.Connect.GitHub.Client.Params do
    @spec branch_list_params(map()) :: keyword()
    @spec branch_source_sha(Req.Request.t(), String.t(), map()) ::
            {:error, term()} | {:ok, String.t()}
    @spec char_unreserved?(char()) :: boolean()
    @spec commit_list_params(map()) :: keyword()
    @spec compare_refs_params(map()) :: keyword()
    @spec decode_release_asset_content(map()) :: {:error, term()} | {:ok, binary()}
    @spec encode_path(String.t()) :: String.t()
    @spec encode_ref(String.t()) :: String.t()
    @spec file_content_params(String.t() | nil) :: keyword()
    @spec file_update_payload(map()) :: map()
    @spec git_ref_path(String.t()) :: String.t()
    @spec issue_comment_list_params(map()) :: keyword()
    @spec pull_request_file_list_params(map()) :: keyword()
    @spec pull_request_list_params(map()) :: keyword()
    @spec ref_already_exists?(term()) :: boolean()
    @spec release_asset_upload_params(map()) :: keyword()
    @spec release_asset_upload_url(String.t()) :: {:error, term()} | {:ok, String.t()}
    @spec release_list_params(map()) :: keyword()
    @spec repository_list_params(map()) :: keyword()
    @spec repository_list_request(map()) :: {String.t(), (term() -> term())}
    @spec search_issue_params(map()) :: keyword()
    @spec search_repository_params(map()) :: keyword()
    @spec updated_pull_request_query(String.t(), term()) :: String.t()
    @spec workflow_run_job_list_params(map()) :: keyword()
    @spec workflow_run_list_params(map()) :: keyword()
    @spec workflow_run_list_request(String.t(), map()) :: {String.t(), keyword()}
    @spec workflow_run_rerun_url(String.t(), integer(), map()) :: String.t()
  end

  public_api Jido.Connect.GitHub.Client.PullRequests do
    @spec create_pull_request(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_pull_request_review_comment(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec get_pull_request(String.t(), integer(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_pull_request_files(map(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_pull_requests(map(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_updated_pull_requests(String.t(), term(), String.t()) ::
            {:error, term()} | {:ok, [map()]}
    @spec merge_pull_request(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec request_pull_request_reviewers(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update_pull_request(String.t(), integer(), map(), String.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Releases do
    @spec create_release(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_releases(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec upload_release_asset(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Repositories do
    @spec compare_refs(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_branch(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_repository(String.t(), String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_branches(map(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_commits(map(), String.t()) :: {:error, term()} | {:ok, [map()]}
    @spec list_repositories(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Response do
    @spec handle_branch_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_check_run_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_commit_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_commit_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_compare_refs_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_error_response(term()) :: {:error, term()}
    @spec handle_file_content_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_file_update_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_git_blob_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_git_tree_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_assignment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_context_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_label_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_map_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_pull_request_file_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_pull_request_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_pull_request_merge_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_pull_request_requested_reviewer_response(term()) ::
            {:error, term()} | {:ok, map()}
    @spec handle_pull_request_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_pull_request_review_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_pull_request_review_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_pull_request_reviewers_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_rate_limit_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_ref_create_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_ref_fetch_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_release_asset_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_release_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_release_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_repository_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_repository_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_issue_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_repository_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_tag_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_updated_pull_request_list_response(term()) :: {:error, term()} | {:ok, [map()]}
    @spec handle_user_installation_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_repository_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workflow_dispatch_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workflow_run_cancel_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workflow_run_job_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workflow_run_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workflow_run_rerun_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Search do
    @spec search_issues(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_repositories(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Client.Transport do
    @spec base_url() :: String.t()
    @spec handle_error_response(term()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t()) :: Req.Request.t()
    @spec with_request_options(keyword(), (-> result)) :: result when result: var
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
    @spec github_app_user_connection(map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec installation_connection(String.t() | integer() | map(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec org_installation_connection(String.t() | integer() | map(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec user_connection(keyword()) :: {:error, term()} | {:ok, map()}
    @spec user_connection(map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec user_installation_connection(String.t() | integer() | map(), keyword()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.GitHub.Handlers.Triggers.PullRequestWebhook do
    @function run: 2
  end

  public_api Jido.Connect.GitHub.OAuth do
    @function exchange_code: 1
    @function revoke_token: 1
    @spec authorize_url(keyword()) :: String.t()
    @spec exchange_code(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec poll_device_authorization(String.t(), keyword()) ::
            {:error, term()} | {:ok, map()} | {:pending, :authorization_pending | :slow_down}
    @spec refresh_token(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec revoke_token(String.t(), keyword()) :: :ok | {:error, term()}
    @spec start_device_authorization(keyword()) :: {:error, term()} | {:ok, map()}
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
