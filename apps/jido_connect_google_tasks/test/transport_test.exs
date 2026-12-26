defmodule Jido.Connect.Google.Tasks.TransportTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Google.Tasks.Client
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_google, :google_req_options)

    Application.put_env(:jido_connect_google, :google_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_google, :google_req_options, opts)
        :error -> Application.delete_env(:jido_connect_google, :google_req_options)
      end
    end)
  end

  @input %{task_list_id: "list", task_id: "task", title: "Title"}
  @routes [
    {:list_task_lists, "GET", "/users/@me/lists"},
    {:get_task_list, "GET", "/users/@me/lists/list"},
    {:create_task_list, "POST", "/users/@me/lists"},
    {:update_task_list, "PUT", "/users/@me/lists/list"},
    {:delete_task_list, "DELETE", "/users/@me/lists/list"},
    {:list_tasks, "GET", "/lists/list/tasks"},
    {:get_task, "GET", "/lists/list/tasks/task"},
    {:create_task, "POST", "/lists/list/tasks"},
    {:update_task, "PUT", "/lists/list/tasks/task"},
    {:delete_task, "DELETE", "/lists/list/tasks/task"},
    {:clear_tasks, "POST", "/lists/list/clear"},
    {:move_task, "POST", "/lists/list/tasks/task/move"}
  ]

  for {operation, method, path} <- @routes do
    test "#{operation} sends an authenticated request and normalizes the response" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert conn.method == unquote(method)
        assert conn.request_path == "/tasks/v1" <> unquote(path)
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        item = %{"id" => "one", "title" => "Title"}
        Req.Test.json(conn, Map.put(item, "items", [item]))
      end)

      assert {:ok, result} = Client.unquote(operation)(@input, "token")
      assert is_map(result)
    end

    test "#{operation} propagates a denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => %{"message" => "denied"}})
      end)

      assert {:error, %{provider: :google}} = Client.unquote(operation)(@input, "token")
    end
  end
end
