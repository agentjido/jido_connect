defmodule Jido.Connect.PostHog.Handlers.Actions.OAuthCredentialsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.PostHog.Client
  alias Jido.Connect.PostHog.Handlers.Actions.{GetEvent, GetPerson, ListInsights}

  defmodule TwoArityClient do
    def get_event("event-001", "token"),
      do: {:ok, %Req.Response{status: 200, body: %{"id" => "event-001"}}}
  end

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_posthog, :posthog_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn -> Application.delete_env(:jido_connect_posthog, :posthog_req_options) end)
  end

  @credentials %{access_token: "pha_access", base_url: "https://eu.posthog.com"}

  test "OAuth leases call the regional API host with the access token" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.host == "eu.posthog.com"
      assert conn.request_path == "/api/projects/7/insights/"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer pha_access"]

      Req.Test.json(conn, %{"results" => [], "next" => nil})
    end)

    assert {:ok, %{insights: [], next: nil}} =
             ListInsights.run(%{}, %{credentials: Map.put(@credentials, :project_id, 7)})
  end

  test "a host-configured Req path_params project is kept when the lease has none" do
    Application.put_env(:jido_connect_posthog, :posthog_req_options,
      plug: {Req.Test, __MODULE__},
      path_params: [project_id: 42]
    )

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/api/projects/42/insights/"
      Req.Test.json(conn, %{"results" => [], "next" => nil})
    end)

    assert {:ok, %{insights: []}} =
             ListInsights.run(%{}, %{credentials: %{api_key: "phx_key"}})
  end

  test "get handlers keep calling two-arity injected clients without lease options" do
    assert {:ok, %{id: "event-001"}} =
             GetEvent.run(%{event_id: "event-001"}, %{
               credentials: %{api_key: "token", posthog_client: TwoArityClient}
             })
  end

  test "get handlers forward the lease base URL and project id" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.host == "eu.posthog.com"
      assert conn.request_path == "/api/projects/42/persons/"
      Req.Test.json(conn, %{"results" => [%{"id" => 1, "distinct_ids" => ["user-1"]}]})
    end)

    assert {:ok, _person} =
             GetPerson.run(%{distinct_id: "user-1"}, %{
               credentials: Map.put(@credentials, :project_id, 42)
             })
  end

  test "credential helpers prefer OAuth access tokens and keep API keys working" do
    assert Client.credential_token(@credentials) == "pha_access"
    assert Client.credential_token(%{api_key: "phx_key"}) == "phx_key"
    assert Client.credential_opts(@credentials) == [base_url: "https://eu.posthog.com"]
    assert Client.credential_opts(%{api_key: "phx_key"}) == []

    assert Client.credential_opts(%{api_key: "phx_key", project_id: 7, base_url: ""}) ==
             [project_id: 7]
  end

  test "project_path uses the lease project id or Req's :project_id placeholder" do
    assert Client.project_path([], "/events/") == "/api/projects/:project_id/events/"
    assert Client.project_path([project_id: 42], "/query/") == "/api/projects/42/query/"
    assert Client.project_path([project_id: "a/b"], "/query/") == "/api/projects/a%2Fb/query/"
  end
end
