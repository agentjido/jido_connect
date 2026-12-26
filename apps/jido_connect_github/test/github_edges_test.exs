defmodule Jido.Connect.GitHub.EdgesTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.GitHub.{AccountSetup, Connections, OAuth}
  alias Jido.Connect.GitHub.Client.{Issues, Normalizer, Params, Transport}

  alias Jido.Connect.GitHub.Handlers.Actions.{
    ListInstallationRepositories,
    ListRepositories,
    SearchIssues,
    SearchRepositories
  }

  alias Plug.Conn

  @opts [client_id: "id", client_secret: "client-secret", required_scopes: ["repo"]]

  setup do
    for key <- [:github_req_options, :github_oauth_req_options] do
      previous = Application.fetch_env(:jido_connect_github, key)
      Application.put_env(:jido_connect_github, key, plug: {Req.Test, __MODULE__}, retry: false)

      on_exit(fn ->
        case previous do
          {:ok, options} -> Application.put_env(:jido_connect_github, key, options)
          :error -> Application.delete_env(:jido_connect_github, key)
        end
      end)
    end

    :ok
  end

  test "token import trims edges and rejects embedded whitespace" do
    assert {:ok, %{fields: %{access_token: "value"}, scopes: ["repo"]}} =
             AccountSetup.import_key("  value ", [])

    assert {:error, %{reason: :invalid_key}} = AccountSetup.import_key("bad token", [])
  end

  test "exchange verifies the account and refresh preserves relative expiry" do
    Req.Test.stub(__MODULE__, fn conn ->
      case conn.request_path do
        "/user" ->
          Req.Test.json(conn, %{id: 42, login: "demo"})

        _token ->
          Req.Test.json(conn, %{
            access_token: "token",
            refresh_token: "refresh",
            scope: "repo",
            expires_in: 60
          })
      end
    end)

    assert {:ok, credential} = AccountSetup.exchange_code("code", @opts)
    assert credential.subject.login == "demo"
    assert credential.subject.id == 42

    assert {:ok, %{expires_at: %DateTime{}, refresh_expires_at: nil}} =
             AccountSetup.refresh("refresh", @opts)

    assert {:error, %{reason: :missing_scopes}} =
             AccountSetup.exchange_code("code", Keyword.put(@opts, :required_scopes, ["other"]))
  end

  test "setup distinguishes pending, invalid and revoked grants" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{error: "authorization_pending"})
    end)

    assert {:pending, :authorization_pending} = AccountSetup.poll_device("code", @opts)

    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(Conn.put_status(conn, 400), %{error: "bad_refresh_token"})
    end)

    assert {:error, %{reason: :reconnect_required}} = AccountSetup.refresh("expired", @opts)
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(Conn.put_status(conn, 403), %{}) end)
    assert {:error, _} = AccountSetup.refresh("invalid", @opts)
    assert {:error, _} = AccountSetup.start_device(@opts)
    assert {:error, _} = OAuth.revoke_token("expired", @opts)
    Req.Test.stub(__MODULE__, fn conn -> Conn.send_resp(conn, 404, "") end)
    assert :ok = OAuth.revoke_token("missing", @opts)
  end

  test "request overrides unwind after exceptions and nested calls" do
    initial = Transport.request("token").options

    Transport.with_request_options([receive_timeout: 123], fn ->
      assert_raise RuntimeError, fn ->
        Transport.with_request_options([receive_timeout: 456], fn ->
          assert Transport.request("token").options.receive_timeout == 456
          raise "stop"
        end)
      end

      assert Transport.request("token").options.receive_timeout == 123
    end)

    assert Transport.request("token").options == initial
  end

  test "issue pagination requests a bounded page with the chosen state" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.request_path == "/repos/acme/repo/issues"

      assert %{"page" => "2", "per_page" => "4", "state" => "closed"} =
               URI.decode_query(conn.query_string)

      Req.Test.json(conn, [])
    end)

    assert {:ok, %{issues: []}} =
             Issues.list_issues_page(
               %{repo: "acme/repo", state: "closed", page: 2, per_page: 4},
               "token"
             )
  end

  test "branch and workflow paths preserve qualified refs and workflow names" do
    assert Params.git_ref_path("refs/tags/one") == "tags/one"
    assert Params.git_ref_path("heads/demo") == "heads/demo"
    assert Params.git_ref_path("demo") == "heads/demo"
    assert Params.ref_already_exists?(%{"errors" => [%{"code" => "already_exists"}]})
    refute Params.ref_already_exists?(nil)
    assert Params.updated_pull_request_query("acme/repo", nil) == "repo:acme/repo is:pr"

    assert {"/repos/acme/repo/actions/workflows/build.yml/runs", _} =
             Params.workflow_run_list_request("acme/repo", %{workflow: "build.yml"})

    for body <- [%{}, %{"message" => "failure"}] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)

      assert {:error, _} =
               Params.branch_source_sha(Transport.request("token"), "acme/repo", %{
                 source_ref: "heads/demo"
               })
    end
  end

  test "CI status priority is independent of input order" do
    for {status, conclusion, expected} <- [
          {"completed", "skipped", "skipped"},
          {"pending", nil, "in_progress"},
          {"completed", nil, "unknown"},
          {"other", nil, "other"},
          {nil, nil, "unknown"}
        ] do
      assert Normalizer.normalize_ci_status(status, conclusion) == expected
    end

    assert Normalizer.aggregate_ci_status([]) == "unknown"

    for {statuses, expected} <- [
          {["success"], "success"},
          {["skipped"], "skipped"},
          {["success", "neutral"], "neutral"},
          {["unknown", "success"], "unknown"},
          {["queued", "failure"], "failure"}
        ] do
      jobs = Enum.map(statuses, &%{ci_status: &1})
      assert Normalizer.aggregate_ci_status(jobs) == expected
      assert Normalizer.aggregate_ci_status(Enum.reverse(jobs)) == expected
    end
  end

  test "missing optional fields use empty values, invalid files are rejected" do
    for n <- [
          :normalize_branch_commit,
          :normalize_ref_object,
          :normalize_check_run_app,
          :normalize_repository_owner,
          :normalize_team,
          :normalize_milestone
        ] do
      assert is_nil(apply(Normalizer, n, [nil]))
    end

    for n <- [
          :normalize_comparison_commits,
          :normalize_comparison_files,
          :normalize_workflow_run_steps,
          :normalize_users,
          :normalize_teams
        ] do
      assert apply(Normalizer, n, [nil]) == []
    end

    assert Normalizer.normalize_rate(nil) == %{}
    assert {:error, _} = Normalizer.normalize_file_content(%{"encoding" => "unknown"})
  end

  test "connections require a tenant and an owner or installation identifier" do
    assert_raise ArgumentError, fn -> Connections.user_connection([]) end
    assert_raise ArgumentError, fn -> Connections.user_connection(tenant_id: "tenant") end

    assert_raise ArgumentError, fn ->
      Connections.installation_connection(%{}, tenant_id: "tenant")
    end

    assert {:ok, connection} =
             Connections.org_installation_connection("42", tenant_id: "tenant", owner_id: "org")

    assert connection.profile == :installation
  end

  test "device authorization rejects missing and remote error fields" do
    for body <- [%{}, %{"error" => "invalid_scope"}] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, _} = AccountSetup.start_device(@opts)
    end

    Req.Test.stub(__MODULE__, fn conn -> Req.Test.transport_error(conn, :timeout) end)
    assert {:error, %{reason: :request_error}} = AccountSetup.exchange_code("code", @opts)
    assert {:error, %{reason: :request_error}} = OAuth.revoke_token("token", @opts)

    assert {:error, _} =
             Params.branch_source_sha(Transport.request("token"), "owner/repo", %{
               source_ref: "main"
             })
  end

  test "actions reject missing clients or installation profiles" do
    runtime = %{credentials: %{}}

    assert {:error, %{reason: :installation_connection_required, subject: :connection}} =
             ListInstallationRepositories.run(%{}, runtime)

    assert {:error, _} =
             ListInstallationRepositories.run(
               %{},
               Map.put(runtime, :credential_lease, %{profile: :installation})
             )

    assert {:error, _} = ListRepositories.run(%{}, runtime)
    assert {:error, _} = SearchIssues.run(%{}, runtime)
    assert {:error, _} = SearchRepositories.run(%{}, runtime)
  end

  test "issue search omits all-state and empty qualifiers" do
    runtime = %{credentials: %{github_client: __MODULE__, access_token: "demo"}}

    assert {:ok, %{results: []}} =
             SearchIssues.run(%{repo: "owner/repo", type: "issue", state: "all"}, runtime)

    assert_received {:query, "repo:owner/repo is:issue"}
    assert {:ok, _} = SearchIssues.run(%{repo: "owner/repo"}, runtime)
    assert_received {:query, "repo:owner/repo state:open"}

    assert {"/repos/owner/repo/actions/runs", _} =
             Params.workflow_run_list_request("owner/repo", %{})
  end

  def search_issues(params, "demo") do
    send(self(), {:query, params.q})
    {:ok, %{results: [], total_count: 0}}
  end
end
