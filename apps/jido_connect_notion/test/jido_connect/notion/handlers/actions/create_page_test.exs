defmodule Jido.Connect.Notion.Handlers.Actions.CreatePageTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Handlers.Actions.CreatePage

  setup {Req.Test, :verify_on_exit!}

  test "run/2 returns page struct" do
    Req.Test.stub(:notion_api, fn conn ->
      Req.Test.json(conn, %{
        "id" => "page-new",
        "archived" => false,
        "url" => "https://www.notion.so/page-new",
        "properties" => %{},
        "parent" => %{"type" => "page_id", "page_id" => "page-parent"}
      })
    end)

    assert {:ok, %{page: page}} =
             CreatePage.run(
               %{parent: %{page_id: "page-parent"}},
               %{credentials: %{api_key: "test-key"}}
             )

    assert page.id == "page-new"
    assert page.archived == false
  end
end
