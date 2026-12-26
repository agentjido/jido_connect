defmodule Jido.Connect.Asana.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Asana.Client
  alias Jido.Connect.Asana.Client.{Projects, Stories, Tasks, Users, Workspaces}
  alias Jido.Connect.Asana.Client.Transport
  alias Jido.Connect.Asana.Handlers.Actions

  alias Jido.Connect.Asana.Normalizer
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_asana, :asana_req_options)

    Application.put_env(:jido_connect_asana, :asana_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} -> Application.put_env(:jido_connect_asana, :asana_req_options, options)
        :error -> Application.delete_env(:jido_connect_asana, :asana_req_options)
      end
    end)
  end

  @requests [
    {:list_workspaces, ["token"]},
    {:list_projects, ["token"]},
    {:list_tasks, ["token"]},
    {:get_task, ["one", "token"]},
    {:search_tasks, ["one", "token"]},
    {:create_task, ["token", %{name: "demo"}]},
    {:update_task, ["one", "token", %{name: "demo"}]},
    {:add_task_project, ["one", "token", "one"]},
    {:remove_task_project, ["one", "token", "one"]},
    {:add_task_tag, ["one", "token", "one"]},
    {:remove_task_tag, ["one", "token", "one"]},
    {:create_story, ["one", "token", %{text: "demo"}]},
    {:list_stories, ["one", "token"]},
    {:get_user, ["one", "token"]},
    {:list_users, ["token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :asana}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  @input %{
    task_gid: "one",
    user_gid: "u",
    workspace_gid: "w",
    project_gid: "p",
    tag_gid: "t",
    name: "Demo",
    text: "note",
    limit: 3,
    query: "demo",
    workspace: "w",
    project: "p"
  }
  @context %{credentials: %{access_token: "token"}}

  for action <- [
        Actions.AddTaskProject,
        Actions.AddTaskTag,
        Actions.CompleteTask,
        Actions.CreateStory,
        Actions.CreateTask,
        Actions.GetTask,
        Actions.GetUser,
        Actions.ListProjects,
        Actions.ListStories,
        Actions.ListTasks,
        Actions.ListUsers,
        Actions.ListWorkspaces,
        Actions.RemoveTaskProject,
        Actions.RemoveTaskTag,
        Actions.SearchTasks,
        Actions.UncompleteTask,
        Actions.UpdateTask
      ] do
    test "#{action} returns a normalized result from the default client" do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, response(unquote(action))) end)
      assert {:ok, result} = unquote(action).run(@input, @context)
      assert is_map(result)
    end
  end

  defp response(action) do
    case action do
      Actions.ListWorkspaces ->
        %{"data" => [fixture("workspace")]}

      Actions.ListProjects ->
        %{"data" => [fixture("project")]}

      Actions.ListUsers ->
        %{"data" => [fixture("user")]}

      Actions.GetUser ->
        %{"data" => fixture("user")}

      Actions.ListStories ->
        %{"data" => [fixture("story")]}

      Actions.CreateStory ->
        %{"data" => fixture("story")}

      action when action in [Actions.ListTasks, Actions.SearchTasks] ->
        %{"data" => [fixture("task")]}

      _ ->
        %{"data" => fixture("task")}
    end
  end

  defp fixture(name) do
    Path.join(__DIR__, "fixtures/asana/#{name}_common.json") |> File.read!() |> Jason.decode!()
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{asana_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  test "the default request maps provider failures to reasons" do
    assert %Req.Request{} = Transport.request("token")

    for {status, body, reason} <- [
          {404, %{"message" => "gone"}, :not_found},
          {429, %{"errors" => [%{"message" => "busy"}]}, :rate_limited},
          {503, %{"description" => "offline"}, :server_error}
        ] do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(status) |> Req.Test.json(body)
      end)

      assert {:error, %{reason: ^reason}} = Client.list_tasks("token")
    end

    Req.Test.stub(__MODULE__, fn conn -> Req.Test.transport_error(conn, :timeout) end)
    assert {:error, %{provider: :asana}} = Client.list_tasks("token")
  end

  test "area clients reject malformed success payloads with default options" do
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{}) end)
    assert {:error, _} = Projects.list("token")
    assert {:error, _} = Workspaces.list("token")
    assert {:error, _} = Users.list("token")
    assert {:error, _} = Users.get("gid", "token")
    assert {:error, _} = Stories.list("gid", "token")
    assert {:error, _} = Stories.create("gid", "token", %{text: "note"})
    assert {:error, _} = Tasks.list("token")
    assert {:error, _} = Tasks.search("gid", "token")
    assert {:error, _} = Tasks.get("gid", "token")
    assert {:error, _} = Tasks.create("token", %{name: "task"})
    assert {:error, _} = Tasks.update("gid", "token", %{name: "task"})
  end

  test "membership changes encode the task ID and accept empty responses" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.request_path =~ "/tasks/one%2Ftwo/"
      Conn.send_resp(conn, 204, "")
    end)

    assert {:ok, %{}} = Tasks.add_project("one/two", "token", "project")
    assert {:ok, %{}} = Tasks.remove_project("one/two", "token", "project")
    assert {:ok, %{}} = Tasks.add_tag("one/two", "token", "tag")
    assert {:ok, %{}} = Tasks.remove_tag("one/two", "token", "tag")
  end

  test "tasks keep numeric fields and the first section in mixed memberships" do
    payload =
      fixture("task")
      |> Map.merge(%{
        "memberships" => [%{}, %{"section" => %{gid: 23}}],
        "projects" => [%{gid: 42}],
        "custom_fields" => [%{"gid" => "score", "number_value" => 0}]
      })

    assert {:ok, task} = Normalizer.task(payload)
    assert task.section_gid == "23"
    assert task.project_gids == ["42"]
    assert task.custom_fields["score"].value == 0
  end
end
