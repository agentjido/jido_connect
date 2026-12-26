defmodule Jido.Connect.Notion.NormalizationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Client.Response
  alias Jido.Connect.Notion.Normalizer

  for {normalize, fixture} <- [
        page: "page_common",
        database: "database_common",
        comment: "comment_common",
        block: "block_common",
        pagination: "pagination_empty",
        user: "user_person",
        rich_text: "rich_text_text"
      ] do
    test "#{normalize} survives a schema round trip" do
      payload =
        Path.join(__DIR__, "fixtures/notion/#{unquote(fixture)}.json")
        |> File.read!()
        |> Jason.decode!()

      check_schema(Normalizer.unquote(normalize)(payload))
    end
  end

  test "additional payload types retain their validated fields" do
    check_schema(Normalizer.property(%{"type" => "checkbox", "checkbox" => false}))
    check_schema(Normalizer.parent_ref(%{"type" => "workspace", "workspace" => true}))
    assert {:ok, %{url: nil}} = file = Normalizer.file(%{"type" => "upload"})
    check_schema(file)
    assert {:error, _} = Normalizer.block(%{})
  end

  defp check_schema({:ok, %module{} = record}) do
    attributes = Map.from_struct(record)
    assert {:ok, ^record} = Zoi.parse(module.schema(), attributes)
    assert module.new!(attributes) == record
  end

  test "search skips unknown objects and rejects invalid pages" do
    assert {:ok, %{results: []}} =
             Response.handle_search_response(results(%{"object" => "unknown"}))

    assert {:error, _} =
             Response.handle_search_response(results(%{"object" => "page", "id" => %{}}))
  end

  for handler <- [
        :handle_query_database_response,
        :handle_block_children_response,
        :handle_comment_list_response
      ] do
    test "#{handler} rejects invalid records" do
      assert {:error, _} = Response.unquote(handler)(results(nil))
    end
  end

  defp results(item), do: {:ok, %{status: 200, body: %{"results" => [item]}}}
end
