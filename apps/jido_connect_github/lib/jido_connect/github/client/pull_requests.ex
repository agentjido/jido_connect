defmodule Jido.Connect.GitHub.Client.PullRequests do
  @moduledoc "GitHub pull request API boundary."

  alias Jido.Connect.Data
  alias Jido.Connect.GitHub.Client.{Params, Response, Transport}

  @doc "Lists pull requests using the supplied state and page filters."
  @spec list_pull_requests(map(), String.t()) :: {:ok, [map()]} | {:error, term()}
  def list_pull_requests(%{repo: repo} = params, access_token)
      when is_binary(repo) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/repos/#{repo}/pulls",
      params: Params.pull_request_list_params(params)
    )
    |> Response.handle_pull_request_list_response()
  end

  @doc "Fetches pull request details and the associated issue."
  @spec get_pull_request(String.t(), integer(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_pull_request(repo, pull_number, access_token)
      when is_binary(repo) and is_integer(pull_number) and is_binary(access_token) do
    req = Transport.request(access_token)

    with {:ok, pull_request} <-
           req
           |> Req.get(url: "/repos/#{repo}/pulls/#{pull_number}")
           |> Response.handle_pull_request_response(),
         {:ok, issue} <-
           req
           |> Req.get(url: "/repos/#{repo}/issues/#{pull_number}")
           |> Response.handle_issue_context_response() do
      {:ok, Map.put(pull_request, :issue, issue)}
    end
  end

  @doc "Lists files changed by a pull request."
  @spec list_pull_request_files(map(), String.t()) :: {:ok, [map()]} | {:error, term()}
  def list_pull_request_files(%{repo: repo, pull_number: pull_number} = params, access_token)
      when is_binary(repo) and is_integer(pull_number) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/repos/#{repo}/pulls/#{pull_number}/files",
      params: Params.pull_request_file_list_params(params)
    )
    |> Response.handle_pull_request_file_list_response()
  end

  @doc "Opens a pull request between the supplied Git refs."
  @spec create_pull_request(String.t(), map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_pull_request(repo, attrs, access_token) when is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/pulls", json: attrs)
    |> Response.handle_pull_request_response()
  end

  @doc "Updates the requested pull request fields."
  @spec update_pull_request(String.t(), integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def update_pull_request(repo, pull_number, attrs, access_token)
      when is_integer(pull_number) and is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(url: "/repos/#{repo}/pulls/#{pull_number}", json: attrs)
    |> Response.handle_pull_request_response()
  end

  @doc "Requests review from the specified users and teams."
  @spec request_pull_request_reviewers(String.t(), integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def request_pull_request_reviewers(repo, pull_number, attrs, access_token)
      when is_integer(pull_number) and is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/repos/#{repo}/pulls/#{pull_number}/requested_reviewers",
      json: Data.compact(attrs)
    )
    |> Response.handle_pull_request_reviewers_response()
  end

  @doc "Posts a review comment on the pull request diff."
  @spec create_pull_request_review_comment(String.t(), integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def create_pull_request_review_comment(repo, pull_number, attrs, access_token)
      when is_binary(repo) and is_integer(pull_number) and is_map(attrs) and
             is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/repos/#{repo}/pulls/#{pull_number}/comments",
      json: Data.compact(attrs)
    )
    |> Response.handle_pull_request_review_comment_response()
  end

  @doc "Requests a merge with the supplied pull request options."
  @spec merge_pull_request(String.t(), integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def merge_pull_request(repo, pull_number, attrs, access_token)
      when is_integer(pull_number) and is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.put(url: "/repos/#{repo}/pulls/#{pull_number}/merge", json: attrs)
    |> Response.handle_pull_request_merge_response()
  end

  @doc "Searches for pull requests updated since the checkpoint."
  @spec list_updated_pull_requests(String.t(), term(), String.t()) ::
          {:ok, [map()]} | {:error, term()}
  def list_updated_pull_requests(repo, checkpoint, access_token) when is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/search/issues",
      params: [
        q: Params.updated_pull_request_query(repo, checkpoint),
        sort: "updated",
        order: "asc",
        per_page: 100
      ]
    )
    |> Response.handle_updated_pull_request_list_response()
  end
end
