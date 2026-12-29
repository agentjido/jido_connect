ExUnit.start(exclude: [:live_smoke])

unless Code.ensure_loaded?(Jido.Connect.TestSupport.LiveSmoke) do
  Code.require_file("../../jido_connect/test/support/live_smoke.ex", __DIR__)
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [jido_connect_jira: [jira_req_options: [plug: {Req.Test, :jira_api}, retry: false]]]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)

defmodule Jido.Connect.Jira.TestRuntime do
  @moduledoc false

  alias Jido.Connect.{Connection, Context}

  def build(opts \\ []) do
    profile = Keyword.get(opts, :profile, :api_token)

    connection =
      Connection.new!(%{
        id: Keyword.get(opts, :connection_id, "jira_conn_1"),
        provider: :jira,
        profile: profile,
        tenant_id: "tenant_1",
        owner_type: :app_user,
        owner_id: "user_1",
        status: :connected,
        scopes: ["read:jira-work", "write:jira-work", "read:jira-configuration"],
        metadata: %{site: Keyword.get(opts, :site, "https://example.atlassian.net")}
      })

    credentials =
      case profile do
        :api_token ->
          %{
            email: Keyword.get(opts, :email, "user@example.com"),
            api_token: Keyword.get(opts, :api_token, "token")
          }

        :oauth2_user ->
          %{access_token: Keyword.get(opts, :access_token, "oauth-token")}
      end

    %{
      provider_client: Keyword.get(opts, :provider_client, Jido.Connect.Jira.MockClient),
      context:
        Context.new!(%{
          tenant_id: "tenant_1",
          actor: %{id: "user_1", type: :app_user},
          connection: connection
        }),
      credentials: credentials
    }
  end
end

defmodule Jido.Connect.Jira.CapturedDelivery do
  @moduledoc false

  # Sanitized administrator webhook deliveries from the live test site, written
  # to test/fixtures/jira/captured by the live smoke test with
  # JIDO_CONNECT_RECORD=1. They are signed with `LiveSmoke.replay_secret/0`.

  @dir Path.expand("fixtures/jira/captured", __DIR__)

  def path(name), do: Path.join(@dir, "#{name}.json")

  def capture!(name), do: name |> path() |> File.read!() |> Jason.decode!()

  def payload!(name), do: name |> capture!() |> Map.fetch!("body") |> Jason.decode!()

  def names do
    @dir
    |> Path.join("*.json")
    |> Path.wildcard()
    |> Enum.map(&Path.basename(&1, ".json"))
    |> Enum.sort()
  end
end

defmodule Jido.Connect.Jira.MockClient do
  @moduledoc false

  alias Jido.Connect.Jira.Client.Request

  def get_issue("PROJ-123", %Request{}, _opts) do
    {:ok,
     %{
       key: "PROJ-123",
       id: "10001",
       url: "https://example.atlassian.net/rest/api/3/issue/10001",
       summary: "Test issue",
       description: "Issue text",
       description_unsupported_nodes: ["mediaSingle"],
       status: %{name: "In Progress", id: "3"},
       issue_type: %{name: "Task", id: "10002", subtask: false},
       project: %{key: "PROJ", name: "Project", id: "10000"},
       assignee: %{account_id: "acct-1", display_name: "Test User", active: true},
       priority: %{name: "Medium", id: "3"},
       labels: ["backend"],
       created_at: "2026-05-15T10:00:00.000+0000",
       updated_at: "2026-05-15T12:00:00.000+0000"
     }}
  end

  def get_issue("PROJ-123", %Request{} = request), do: get_issue("PROJ-123", request, [])

  def search_issues("project = PROJ ORDER BY updated DESC", %Request{}, opts) do
    {:ok,
     %{
       issues: [
         %{
           key: "PROJ-123",
           id: "10001",
           summary: "Test issue",
           status: %{name: "In Progress", id: "3"},
           project: %{key: "PROJ", name: "Project", id: "10000"},
           updated_at: "2026-05-15T12:00:00.000+0000"
         }
       ],
       next_page_token: if(Keyword.get(opts, :next_page_token), do: nil, else: "page-2"),
       is_last: Keyword.get(opts, :next_page_token) != nil,
       max_results: Keyword.get(opts, :max_results, 50)
     }}
  end

  def list_projects(%Request{}, opts) do
    {:ok,
     %{
       projects: [
         %{key: "PROJ", id: "10000", name: "Project Alpha", project_type: "software"},
         %{key: "TEAM", id: "10001", name: "Team Operations", project_type: "business"}
       ],
       total: 2,
       start_at: Keyword.get(opts, :start_at, 0),
       max_results: Keyword.get(opts, :max_results, 50),
       is_last: true
     }}
  end

  def get_project("PROJ", %Request{}) do
    {:ok,
     %{
       key: "PROJ",
       id: "10000",
       name: "Project Alpha",
       project_type: "software",
       style: "classic",
       description: "Main software project for the Alpha product line.",
       lead: %{account_id: "acct-1", display_name: "Alice Nakamura", active: true}
     }}
  end

  def list_field_schemas(%Request{}, _opts) do
    {:ok,
     %{
       fields: [
         %{id: "summary", name: "Summary", key: "summary", custom: false, searchable: true},
         %{id: "assignee", name: "Assignee", key: "assignee", custom: false, searchable: true},
         %{
           id: "customfield_10001",
           name: "Story Points",
           key: "customfield_10001",
           custom: true,
           searchable: true
         }
       ],
       total: 3
     }}
  end

  def create_issue(
        %{
          project: %{key: "PROJ"},
          issuetype: %{name: "Task"},
          summary: "New issue"
        },
        %Request{}
      ) do
    {:ok,
     %{
       key: "PROJ-124",
       id: "10002",
       url: "https://example.atlassian.net/rest/api/3/issue/10002",
       summary: "New issue",
       status: %{name: "To Do", id: "1"},
       issue_type: %{name: "Task", id: "10002", subtask: false},
       project: %{key: "PROJ", name: "Project", id: "10000"},
       labels: [],
       created_at: "2026-05-15T14:00:00.000+0000",
       updated_at: "2026-05-15T14:00:00.000+0000"
     }}
  end

  def update_issue("PROJ-123", _fields, %Request{}), do: {:ok, %{updated: true}}

  def transition_issue("PROJ-123", "21", %Request{}, _opts),
    do: {:ok, %{transitioned: true}}

  def assign_issue("PROJ-123", "acct-1", %Request{}), do: {:ok, %{assigned: true}}

  def add_comment("PROJ-123", _body_text, %Request{}) do
    {:ok,
     %{
       id: "20010",
       body: "Test comment body",
       created_at: "2026-05-15T14:00:00.000+0000"
     }}
  end
end

# Ensure Req.Test.Ownership is running so that client tests can run without the
# full application supervision tree.
unless Process.whereis(Req.Test.Ownership) do
  {:ok, _} = Req.Test.Ownership.start_link(name: Req.Test.Ownership)
end
