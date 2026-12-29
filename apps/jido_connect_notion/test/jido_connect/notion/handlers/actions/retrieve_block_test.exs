defmodule Jido.Connect.Notion.Handlers.Actions.RetrieveBlockTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Handlers.Actions.RetrieveBlock

  setup {Req.Test, :verify_on_exit!}

  test "run/2 returns block struct" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "id" => "block-001",
        "type" => "paragraph",
        "has_children" => false,
        "paragraph" => %{
          "rich_text" => [%{"plain_text" => "Hello"}],
          "color" => "default"
        }
      })
    end)

    assert {:ok, %{block: block}} =
             RetrieveBlock.run(%{block_id: "block-001"}, %{credentials: %{api_key: "test-key"}})

    assert block.id == "block-001"
    assert block.type == "paragraph"
  end
end
