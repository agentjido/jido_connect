defmodule Jido.Connect.Linear.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Linear.Client
  alias Jido.Connect.Linear.Client.{Normalizer, Transport}
  alias Jido.Connect.Linear.Client.Response
  alias Jido.Connect.Linear.Handlers.Actions
  alias Jido.Connect.Linear.OAuth

  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_linear, :linear_req_options)

    Application.put_env(:jido_connect_linear, :linear_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} -> Application.put_env(:jido_connect_linear, :linear_req_options, options)
        :error -> Application.delete_env(:jido_connect_linear, :linear_req_options)
      end
    end)
  end

  @requests [
    {:get_issue, ["one", {:oauth2, "token"}]},
    {:search_issues, [%{}, {:oauth2, "token"}]},
    {:create_issue,
     [
       %{
         title: "demo",
         body: "demo",
         name: "demo",
         team_id: "one",
         subject: "demo",
         comment: "demo"
       },
       {:oauth2, "token"}
     ]},
    {:update_issue, ["one", %{title: "demo"}, {:oauth2, "token"}]},
    {:list_teams, [{:oauth2, "token"}]},
    {:list_comments, ["one", {:oauth2, "token"}]},
    {:get_team, ["one", {:oauth2, "token"}]},
    {:add_comment, ["one", "one", {:oauth2, "token"}]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :linear}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  @input %{
    issue_id: "one",
    team_id: "team",
    title: "Title",
    body: "text",
    assignee_id: "user",
    labels: ["label"],
    priority: 1,
    status: "open",
    filter: %{},
    after: "cursor"
  }
  @context %{credentials: %{access_token: "token"}}

  for action <- [
        Actions.AddComment,
        Actions.AssignIssue,
        Actions.CreateIssue,
        Actions.GetIssue,
        Actions.GetTeam,
        Actions.ListComments,
        Actions.ListTeams,
        Actions.SearchIssues,
        Actions.SetIssueLabels,
        Actions.SetIssueStatus,
        Actions.UpdateIssue
      ] do
    test "#{action} returns a normalized result from the default client" do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, response(unquote(action))) end)
      assert {:ok, result} = unquote(action).run(@input, @context)
      assert is_map(result)
    end
  end

  defp response(_action) do
    issue = fixture("issue")
    team = fixture("team")
    comment = fixture("comment")

    %{
      "data" => %{
        "issue" => issue,
        "issueCreate" => %{"issue" => issue},
        "issueUpdate" => %{"success" => true},
        "team" => team,
        "commentCreate" => %{"comment" => comment},
        "issues" => page(issue),
        "teams" => page(team),
        "comments" => page(comment)
      }
    }
  end

  defp page(item), do: %{"nodes" => [item], "pageInfo" => %{"hasNextPage" => false}}

  defp fixture(name) do
    Path.join(__DIR__, "fixtures/linear/#{name}_common.json") |> File.read!() |> Jason.decode!()
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{linear_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  test "distinguishes GraphQL errors from data and malformed results" do
    assert {:ok, %{"key" => 1}} =
             Response.handle_graphql_response(
               {:ok, %{status: 200, body: %{"data" => %{"key" => 1}}}}
             )

    assert {:error, _} = Response.handle_graphql_response({:ok, %{status: 200, body: []}})
    body = %{"errors" => [%{"message" => "forbidden"}]}
    assert {:error, _} = Response.handle_graphql_response({:ok, %{status: 200, body: body}})
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)

    for {operation, arguments} <- @requests do
      assert {:error, %{provider: :linear}} = apply(Client, operation, arguments)
    end
  end

  test "maps priority integers to labels and ignores invalid values" do
    for {value, label} <- [{0, "No priority"}, {2, "High"}, {4, "Low"}] do
      assert {:ok, %{priority: %{label: ^label}}} =
               Normalizer.issue(Map.put(fixture("issue"), "priority", value))
    end

    assert {:ok, %{priority: nil}} =
             Normalizer.issue(Map.put(fixture("issue"), "priority", "unknown"))
  end

  test "works with a query that has no variables" do
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{"data" => %{"value" => 1}}) end)

    assert {:ok, %{status: 200}} =
             Transport.graphql(Transport.request("token"), "query { value }")
  end

  test "maps failed code and refresh requests to provider errors" do
    key = :linear_oauth_req_options
    previous = Application.fetch_env(:jido_connect_linear, key)
    Application.put_env(:jido_connect_linear, key, plug: {Req.Test, __MODULE__}, retry: false)

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_linear, key, opts)
        :error -> Application.delete_env(:jido_connect_linear, key)
      end
    end)

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      conn |> Conn.put_status(400) |> Req.Test.json(%{"error_description" => "denied"})
    end)

    opts = [
      subdomain: "example",
      client_id: "test",
      client_secret: "test",
      redirect_uri: "https://example.org"
    ]

    assert {:error, _} = OAuth.exchange_code("code", opts)
    assert {:error, _} = OAuth.refresh_token("refresh", opts)
  end

  test "issues omit invalid labels and assignees" do
    payload =
      fixture("issue")
      |> Map.merge(%{
        "labels" => %{"nodes" => [nil, %{"id" => %{}}]},
        "assignee" => %{"id" => %{}}
      })

    assert {:ok, issue} = Normalizer.issue(payload)
    assert issue.labels == []
    assert is_nil(issue.assignee)
  end
end
