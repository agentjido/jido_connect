defmodule Jido.Connect.Notion.Handlers.Actions.SearchTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Handlers.Actions.Search

  setup {Req.Test, :verify_on_exit!}

  test "run/2 delegates to default client" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "object" => "list",
        "results" => [
          %{
            "object" => "page",
            "id" => "page-001",
            "archived" => false,
            "properties" => %{},
            "parent" => %{"type" => "workspace", "workspace" => true}
          }
        ],
        "has_more" => false,
        "next_cursor" => nil
      })
    end)

    assert {:ok, %{results: results, has_more: false}} =
             Search.run(%{query: "test"}, %{credentials: %{api_key: "test-key"}})

    assert length(results) == 1
  end

  test "run/2 delegates to injected client" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "object" => "list",
        "results" => [],
        "has_more" => false,
        "next_cursor" => nil
      })
    end)

    assert {:ok, %{results: []}} =
             Search.run(%{query: "empty"}, %{
               credentials: %{api_key: "test-key", notion_client: Jido.Connect.Notion.Client}
             })
  end
end
