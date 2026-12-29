defmodule Jido.Connect.Notion.Handlers.Actions.ListBlockChildrenTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Handlers.Actions.ListBlockChildren

  setup {Req.Test, :verify_on_exit!}

  test "run/2 returns paginated block children" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "object" => "list",
        "results" => [
          %{
            "id" => "block-child-001",
            "type" => "paragraph",
            "has_children" => false,
            "paragraph" => %{
              "rich_text" => [%{"plain_text" => "Child text"}],
              "color" => "default"
            }
          }
        ],
        "has_more" => true,
        "next_cursor" => "cursor-next"
      })
    end)

    assert {:ok, %{results: results, has_more: true, next_cursor: "cursor-next"}} =
             ListBlockChildren.run(
               %{block_id: "block-001"},
               %{credentials: %{api_key: "test-key"}}
             )

    assert length(results) == 1
  end
end
