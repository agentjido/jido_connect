defmodule Jido.Connect.GitHub.ResponseBoundaryTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.GitHub.Client.Response

  for handler <- [
        :handle_user_response,
        :handle_user_installation_list_response,
        :handle_rate_limit_response,
        :handle_list_response,
        :handle_repository_list_response,
        :handle_user_repository_list_response,
        :handle_repository_response,
        :handle_branch_list_response,
        :handle_ref_fetch_response,
        :handle_ref_create_response,
        :handle_commit_list_response,
        :handle_compare_refs_response,
        :handle_file_content_response,
        :handle_file_update_response,
        :handle_pull_request_list_response,
        :handle_search_issue_response,
        :handle_updated_pull_request_list_response,
        :handle_search_repository_response,
        :handle_pull_request_response,
        :handle_pull_request_review_list_response,
        :handle_pull_request_requested_reviewer_response,
        :handle_check_run_list_response,
        :handle_commit_response,
        :handle_git_tree_response,
        :handle_git_blob_response,
        :handle_pull_request_file_list_response,
        :handle_workflow_run_list_response,
        :handle_release_list_response,
        :handle_release_response,
        :handle_release_asset_response,
        :handle_tag_list_response,
        :handle_workflow_run_job_list_response,
        :handle_workflow_run_rerun_response,
        :handle_workflow_run_cancel_response,
        :handle_workflow_dispatch_response,
        :handle_pull_request_merge_response,
        :handle_pull_request_reviewers_response,
        :handle_pull_request_review_comment_response,
        :handle_issue_response,
        :handle_label_list_response,
        :handle_issue_assignment_response,
        :handle_comment_response,
        :handle_comment_list_response,
        :handle_map_response,
        :handle_issue_context_response,
        :handle_error_response
      ] do
    test "#{handler} removes the raw error payload" do
      response = {:ok, %{status: 403, body: %{"private" => "not for display"}}}

      assert {:error, %ProviderError{details: details}} =
               apply(Response, unquote(handler), [response])

      refute Map.has_key?(details, :body)
      refute Map.has_key?(details, "body")
    end

    test "#{handler} rejects malformed successful responses" do
      response = {:ok, %{status: 200, body: :malformed}}
      assert {:error, %ProviderError{}} = apply(Response, unquote(handler), [response])
    end
  end

  for handler <- [
        :handle_repository_list_response,
        :handle_file_content_response,
        :handle_search_issue_response,
        :handle_updated_pull_request_list_response,
        :handle_search_repository_response,
        :handle_workflow_run_list_response,
        :handle_workflow_run_job_list_response
      ] do
    test "#{handler} checks required fields" do
      response = {:ok, %{status: 200, body: %{}}}
      assert {:error, %ProviderError{}} = apply(Response, unquote(handler), [response])
    end
  end
end
