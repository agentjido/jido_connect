defmodule Jido.Connect.Notion.BlockRequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Notion.Client.{Blocks, Comments}
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_notion, :notion_req_options)
    Application.put_env(:jido_connect_notion, :notion_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_notion, :notion_req_options, opts)
        :error -> Application.delete_env(:jido_connect_notion, :notion_req_options)
      end
    end)
  end

  test "block updates use only explicit type data" do
    for {params, expected} <- [
          {%{type: "paragraph", paragraph: %{rich_text: []}},
           %{"paragraph" => %{"rich_text" => []}}},
          {%{type: "paragraph"}, %{}},
          {%{type: "unregistered-notion-type-175"}, %{}}
        ] do
      expect_body(expected)
      assert {:error, _} = Blocks.update_block("id", params, "token")
    end
  end

  test "missing optional fields stay out of append and comment requests" do
    expect_body(%{"after" => "id"})
    assert {:error, _} = Blocks.append_block_children("id", %{after: "id"}, "token")
    expect_body(%{"discussion_id" => "id"})
    assert {:error, _} = Comments.create_comment(%{discussion_id: "id"}, "token")

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.query_string == ""
      Req.Test.json(conn, %{"results" => []})
    end)

    assert {:ok, _} = Comments.list_comments(%{}, "token")
  end

  defp expect_body(expected) do
    Req.Test.stub(__MODULE__, fn conn ->
      {:ok, body, conn} = Conn.read_body(conn)
      assert Jason.decode!(body) == expected
      Req.Test.json(Conn.put_status(conn, 400), %{"message" => "missing input"})
    end)
  end
end
