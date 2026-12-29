defmodule Jido.Connect.Notion.Handlers.Actions.GetDatabaseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Handlers.Actions.GetDatabase

  setup {Req.Test, :verify_on_exit!}

  test "run/2 returns database struct" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "id" => "db-001",
        "title" => [%{"plain_text" => "Tasks"}],
        "properties" => %{},
        "parent" => %{"type" => "page_id", "page_id" => "page-001"}
      })
    end)

    assert {:ok, %{database: db}} =
             GetDatabase.run(%{database_id: "db-001"}, %{credentials: %{api_key: "test-key"}})

    assert db.id == "db-001"
  end
end
