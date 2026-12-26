defmodule Jido.Connect.Jira.Client do
  @moduledoc """
  Jira Cloud REST client boundary.

  Each call receives a Jira client request. The request binds the selected
  connection, its auth profile, its endpoint, and its leased credential fields.
  """

  alias Jido.Connect.Jira.Client.{Request, Response, Transport}

  @doc "Builds a request from the provider handler runtime."
  defdelegate request_context(runtime), to: Request, as: :from_runtime

  @doc "Returns the injected provider client or the built-in client."
  @spec resolve(map()) :: module()
  def resolve(%{provider_client: client}) when is_atom(client) and not is_nil(client), do: client
  def resolve(_runtime), do: __MODULE__

  defdelegate list_boards(request, opts \\ []), to: Jido.Connect.Jira.Client.Boards, as: :list
  defdelegate get_board(id, request), to: Jido.Connect.Jira.Client.Boards, as: :get
  defdelegate create_board(attrs, request), to: Jido.Connect.Jira.Client.Boards, as: :create

  defdelegate list_filters(request, opts \\ []), to: Jido.Connect.Jira.Client.Filters, as: :list
  defdelegate get_filter(id, request), to: Jido.Connect.Jira.Client.Filters, as: :get
  defdelegate create_filter(attrs, request), to: Jido.Connect.Jira.Client.Filters, as: :create
  defdelegate update_filter(id, attrs, request), to: Jido.Connect.Jira.Client.Filters, as: :update

  defdelegate get_filter_columns(id, request),
    to: Jido.Connect.Jira.Client.Filters,
    as: :get_columns

  defdelegate update_filter_columns(id, columns, request),
    to: Jido.Connect.Jira.Client.Filters,
    as: :update_columns

  defdelegate replace_filter_shares(id, attrs, request),
    to: Jido.Connect.Jira.Client.Filters,
    as: :replace_shares

  defdelegate list_issue_transitions(issue_key, request),
    to: Jido.Connect.Jira.Client.IssueLifecycle,
    as: :list_transitions

  defdelegate delete_issue(issue_key, request),
    to: Jido.Connect.Jira.Client.IssueLifecycle,
    as: :delete

  defdelegate list_plans(request, opts \\ []), to: Jido.Connect.Jira.Client.Plans, as: :list
  defdelegate get_plan(id, request), to: Jido.Connect.Jira.Client.Plans, as: :get
  defdelegate create_plan(attrs, request), to: Jido.Connect.Jira.Client.Plans, as: :create
  defdelegate update_plan(id, attrs, request), to: Jido.Connect.Jira.Client.Plans, as: :update

  defdelegate duplicate_plan(id, name, request),
    to: Jido.Connect.Jira.Client.Plans,
    as: :duplicate

  defdelegate archive_plan(id, request), to: Jido.Connect.Jira.Client.Plans, as: :archive
  defdelegate trash_plan(id, request), to: Jido.Connect.Jira.Client.Plans, as: :trash

  @doc """
  Fetches a single Jira issue by key, such as `PROJ-123`, or numeric ID, such
  as `10001`.

  `:fields` selects the Jira fields to return; without it Jira returns all
  fields. The result lists requested fields that Jira left out in
  `missing_fields`.

  The identifier is percent-encoded as one path segment. An empty identifier,
  `.` and `..` fail with a `Jido.Connect.Error.ValidationError` before a
  request is sent, because a URL path resolves them as dot segments.
  """
  @spec get_issue(String.t(), Request.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def get_issue(issue_key, %Request{} = request, opts \\ []) when is_binary(issue_key) do
    fields = Keyword.get(opts, :fields)
    params = if fields, do: %{fields: Enum.join(fields, ",")}, else: %{}

    with {:ok, segment} <- Request.issue_segment(issue_key) do
      request
      |> Transport.request()
      |> Req.get(url: Request.url(request, "/rest/api/3/issue/" <> segment), params: params)
      |> Response.handle_issue_response(fields || ["*all"])
    end
  end

  @doc "Searches Jira issues with JQL; see `Jido.Connect.Jira.Client.IssueSearch`."
  defdelegate search_issues(jql, request, opts \\ []),
    to: Jido.Connect.Jira.Client.IssueSearch,
    as: :search

  @doc "Lists one page of an issue's comments; see `Jido.Connect.Jira.Client.Comments`."
  defdelegate list_comments(issue_key, request, opts \\ []),
    to: Jido.Connect.Jira.Client.Comments,
    as: :list

  @doc "Creates a new Jira issue."
  @spec create_issue(map(), Request.t()) :: {:ok, map()} | {:error, term()}
  def create_issue(attrs, %Request{} = request) when is_map(attrs) do
    request
    |> Transport.request()
    |> Req.post(url: Request.url(request, "/rest/api/3/issue"), json: %{fields: attrs})
    |> Response.handle_issue_create_response()
  end

  @doc "Lists Jira projects visible to the authenticated user."
  @spec list_projects(Request.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def list_projects(%Request{} = request, opts \\ []) when is_list(opts) do
    params = %{
      startAt: Keyword.get(opts, :start_at, 0),
      maxResults: Keyword.get(opts, :max_results, 50)
    }

    request
    |> Transport.request()
    |> Req.get(url: Request.url(request, "/rest/api/3/project/search"), params: params)
    |> Response.handle_project_list_response()
  end

  @doc "Fetches a single Jira project by key or ID."
  @spec get_project(String.t(), Request.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def get_project(project_key, %Request{} = request, _opts \\ []) when is_binary(project_key) do
    request
    |> Transport.request()
    |> Req.get(url: Request.url(request, "/rest/api/3/project/#{project_key}"))
    |> Response.handle_project_response()
  end

  @doc """
  Updates the fields of a Jira issue, given by key or numeric ID.

  The identifier is percent-encoded as one path segment, as in
  `get_issue/3`. An empty identifier, `.` and `..` fail with a
  `Jido.Connect.Error.ValidationError` before a request is sent.
  """
  @spec update_issue(String.t(), map(), Request.t()) :: {:ok, map()} | {:error, term()}
  def update_issue(issue_key, fields, %Request{} = request)
      when is_binary(issue_key) and is_map(fields) do
    with {:ok, segment} <- Request.issue_segment(issue_key) do
      request
      |> Transport.request()
      |> Req.put(
        url: Request.url(request, "/rest/api/3/issue/" <> segment),
        json: %{fields: fields}
      )
      |> Response.handle_update_response()
    end
  end

  @doc """
  Transitions a Jira issue, given by key or numeric ID, to a new status.

  The identifier is percent-encoded as one path segment, as in
  `get_issue/3`. An empty identifier, `.` and `..` fail with a
  `Jido.Connect.Error.ValidationError` before a request is sent.
  """
  @spec transition_issue(String.t(), String.t(), Request.t(), keyword()) ::
          {:ok, map()} | {:error, term()}
  def transition_issue(issue_key, transition_id, %Request{} = request, opts \\ [])
      when is_binary(issue_key) and is_binary(transition_id) do
    body = %{transition: %{id: transition_id}}
    body = if fields = Keyword.get(opts, :fields), do: Map.put(body, :fields, fields), else: body

    with {:ok, segment} <- Request.issue_segment(issue_key) do
      request
      |> Transport.request()
      |> Req.post(
        url: Request.url(request, "/rest/api/3/issue/#{segment}/transitions"),
        json: body
      )
      |> Response.handle_transition_response()
    end
  end

  @doc """
  Assigns a Jira issue, given by key or numeric ID, to a user by account ID.

  The identifier is percent-encoded as one path segment, as in
  `get_issue/3`. An empty identifier, `.` and `..` fail with a
  `Jido.Connect.Error.ValidationError` before a request is sent.
  """
  @spec assign_issue(String.t(), String.t(), Request.t()) :: {:ok, map()} | {:error, term()}
  def assign_issue(issue_key, account_id, %Request{} = request)
      when is_binary(issue_key) and is_binary(account_id) do
    with {:ok, segment} <- Request.issue_segment(issue_key) do
      request
      |> Transport.request()
      |> Req.put(
        url: Request.url(request, "/rest/api/3/issue/#{segment}/assignee"),
        json: %{accountId: account_id}
      )
      |> Response.handle_assign_response()
    end
  end

  @doc """
  Adds a plain-text comment to a Jira issue, given by key or numeric ID.

  The identifier is percent-encoded as one path segment, as in
  `get_issue/3`. An empty identifier, `.` and `..` fail with a
  `Jido.Connect.Error.ValidationError` before a request is sent.
  """
  @spec add_comment(String.t(), String.t(), Request.t()) :: {:ok, map()} | {:error, term()}
  def add_comment(issue_key, body_text, %Request{} = request)
      when is_binary(issue_key) and is_binary(body_text) do
    body = %{
      body: %{
        type: "doc",
        version: 1,
        content: [%{type: "paragraph", content: [%{type: "text", text: body_text}]}]
      }
    }

    with {:ok, segment} <- Request.issue_segment(issue_key) do
      request
      |> Transport.request()
      |> Req.post(
        url: Request.url(request, "/rest/api/3/issue/#{segment}/comment"),
        json: body
      )
      |> Response.handle_comment_response()
    end
  end

  @doc "Lists all Jira field schemas."
  @spec list_field_schemas(Request.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def list_field_schemas(%Request{} = request, opts \\ []) when is_list(opts) do
    params = if expand = Keyword.get(opts, :expand), do: %{expand: expand}, else: %{}

    request
    |> Transport.request()
    |> Req.get(url: Request.url(request, "/rest/api/3/field"), params: params)
    |> Response.handle_field_schema_list_response()
  end
end
