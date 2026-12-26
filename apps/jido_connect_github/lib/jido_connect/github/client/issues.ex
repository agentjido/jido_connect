defmodule Jido.Connect.GitHub.Client.Issues do
  @moduledoc "GitHub issue and issue-comment API boundary."

  alias Jido.Connect.GitHub.Client.{Params, Response, Transport}
  alias Jido.Connect.Polling

  @doc "Lists repository issues in the requested state."
  @spec list_issues(String.t(), String.t(), String.t()) :: {:ok, [map()]} | {:error, term()}
  def list_issues(repo, state, access_token) when is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/repos/#{repo}/issues",
      params: [state: state, sort: "created", direction: "desc", per_page: 100]
    )
    |> Response.handle_list_response()
  end

  @doc "Fetches a page of issues in reverse creation order."
  @spec list_issues_page(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_issues_page(%{repo: repo} = params, access_token)
      when is_binary(repo) and is_map(params) and is_binary(access_token) do
    alias Jido.Connect.GitHub.Client.Pagination

    with {:ok, page} <- Pagination.validate(params),
         {:ok, issues} <-
           access_token
           |> Transport.request()
           |> Req.get(
             url: "/repos/#{repo}/issues",
             params: [
               state: Map.get(params, :state, "open"),
               sort: "created",
               direction: "desc",
               page: page.page,
               per_page: page.per_page
             ]
           )
           |> Response.handle_list_response() do
      {:ok, %{issues: issues, page: Pagination.metadata(page, length(issues))}}
    end
  end

  @doc "Creates an issue with the supplied repository fields."
  @spec create_issue(String.t(), map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_issue(repo, attrs, access_token) when is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/issues", json: attrs)
    |> Response.handle_issue_response()
  end

  @doc "Updates the selected issue fields."
  @spec update_issue(String.t(), integer(), map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_issue(repo, issue_number, attrs, access_token)
      when is_integer(issue_number) and is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(url: "/repos/#{repo}/issues/#{issue_number}", json: attrs)
    |> Response.handle_issue_response()
  end

  @doc "Adds labels and returns the resulting issue labels."
  @spec add_issue_labels(String.t(), integer(), [String.t()], String.t()) ::
          {:ok, [map()]} | {:error, term()}
  def add_issue_labels(repo, issue_number, labels, access_token)
      when is_integer(issue_number) and is_list(labels) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/issues/#{issue_number}/labels", json: %{labels: labels})
    |> Response.handle_label_list_response()
  end

  @doc "Removes one label and returns the remaining issue labels."
  @spec remove_issue_label(String.t(), integer(), String.t(), String.t()) ::
          {:ok, [map()]} | {:error, term()}
  def remove_issue_label(repo, issue_number, label, access_token)
      when is_integer(issue_number) and is_binary(label) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/repos/#{repo}/issues/#{issue_number}/labels/#{encode_label(label)}")
    |> Response.handle_label_list_response()
  end

  @doc "Adds the supplied GitHub logins to the issue assignees."
  @spec assign_issue(String.t(), integer(), [String.t()], String.t()) ::
          {:ok, map()} | {:error, term()}
  def assign_issue(repo, issue_number, assignees, access_token)
      when is_integer(issue_number) and is_list(assignees) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/repos/#{repo}/issues/#{issue_number}/assignees",
      json: %{assignees: assignees}
    )
    |> Response.handle_issue_assignment_response()
  end

  @doc "Posts a comment on an issue or pull request."
  @spec create_issue_comment(String.t(), integer(), String.t(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def create_issue_comment(repo, issue_number, body, access_token)
      when is_integer(issue_number) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/issues/#{issue_number}/comments", json: %{body: body})
    |> Response.handle_comment_response()
  end

  @doc "Lists comments for the selected issue or pull request."
  @spec list_issue_comments(map(), String.t()) :: {:ok, [map()]} | {:error, term()}
  def list_issue_comments(%{repo: repo, issue_number: issue_number} = params, access_token)
      when is_binary(repo) and is_integer(issue_number) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/repos/#{repo}/issues/#{issue_number}/comments",
      params: Params.issue_comment_list_params(params)
    )
    |> Response.handle_comment_list_response()
  end

  @doc "Closes the specified repository issue."
  @spec close_issue(String.t(), integer(), String.t()) :: {:ok, map()} | {:error, term()}
  def close_issue(repo, number, access_token)
      when is_integer(number) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/repos/#{repo}/issues/#{number}",
      json: %{state: "closed", state_reason: "completed"}
    )
    |> Response.handle_issue_response()
  end

  @doc "Lists issues for the polling checkpoint."
  @spec list_new_issues(String.t(), term(), String.t()) :: {:ok, [map()]} | {:error, term()}
  def list_new_issues(repo, checkpoint, access_token) when is_binary(access_token) do
    params =
      [
        state: "all",
        sort: "updated",
        direction: "asc",
        per_page: 100
      ]
      |> Polling.put_checkpoint_param(:since, checkpoint)

    access_token
    |> Transport.request()
    |> Req.get(url: "/repos/#{repo}/issues", params: params)
    |> Response.handle_list_response()
  end

  defp encode_label(label), do: URI.encode(label, &URI.char_unreserved?/1)
end
