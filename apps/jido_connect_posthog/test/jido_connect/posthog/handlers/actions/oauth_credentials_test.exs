defmodule Jido.Connect.PostHog.Handlers.Actions.OAuthCredentialsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.PostHog.Client
  alias Jido.Connect.PostHog.Handlers.Actions.{GetPerson, ListInsights}

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_posthog, :posthog_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn -> Application.delete_env(:jido_connect_posthog, :posthog_req_options) end)
  end

  @credentials %{access_token: "pha_access", base_url: "https://eu.posthog.com"}

  test "OAuth leases call the regional API host with the access token" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.host == "eu.posthog.com"
      assert conn.request_path == "/api/projects/@current/insights/"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer pha_access"]

      Req.Test.json(conn, %{"results" => [], "next" => nil})
    end)

    assert {:ok, %{insights: [], next: nil}} =
             ListInsights.run(%{}, %{credentials: @credentials})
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

  test "project_path uses the lease project id or PostHog's @current project" do
    assert Client.project_path([], "/events/") == "/api/projects/@current/events/"
    assert Client.project_path([project_id: 42], "/query/") == "/api/projects/42/query/"
    assert Client.project_path([project_id: "a/b"], "/query/") == "/api/projects/a%2Fb/query/"
  end
end
