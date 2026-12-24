defmodule Jido.Connect.Catalog.RankerTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{ItemSearchResult, Ranker, ToolSearchResult}
  alias Jido.Connect.CatalogFixtures.Integration

  @modules [Integration]
  @action_ref "catalog:action:catalog.item.get"
  @trigger_ref "catalog:trigger:catalog.item.created"

  defmodule Rankers do
    @moduledoc false

    def tuples(_query, _candidates) do
      {:ok, [{:catalog, :trigger, "catalog.item.created"}, {"catalog", "catalog.item.get"}]}
    end

    def with_refs(_query, _candidates, refs), do: refs
    def invalid(_query, _candidates), do: :not_a_list
  end

  defmodule NoRankCallback do
    @moduledoc false
  end

  defp refs(results), do: Enum.map(results, &result_ref/1)

  defp result_ref(%ItemSearchResult{item: item}), do: item.ref
  defp result_ref(%ToolSearchResult{tool: tool}), do: "#{tool.provider}.#{tool.id}"

  defp search(ranker), do: Catalog.search_items("item", modules: @modules, ranker: ranker)

  test "module/function rankers can return {:ok, tuple refs}" do
    assert [trigger, action] = search({Rankers, :tuples})

    assert trigger.item.ref == @trigger_ref
    assert trigger.metadata.ranker == %{rank: 1}
    assert action.item.ref == @action_ref
    assert action.metadata.ranker == %{rank: 2}
  end

  test "module/function/args rankers resolve string-keyed refs and skip duplicates" do
    ranked = [
      %{"ref" => @trigger_ref, "reason" => "events first"},
      %{"provider" => "catalog", "type" => "trigger", "id" => "catalog.item.created"},
      %{"provider" => "catalog", "type" => "action", "id" => "catalog.item.get"}
    ]

    assert [trigger, action] = search({Rankers, :with_refs, [ranked]})

    assert trigger.item.ref == @trigger_ref
    assert trigger.metadata.ranker == %{rank: 1, reason: "events first"}
    assert action.item.ref == @action_ref
    assert action.metadata.ranker == %{rank: 2}
  end

  test "map refs accept provider with tool_id and ignore unknown types" do
    ranked = [
      %{provider: :catalog, type: :unknown_kind, id: "catalog.item.get"},
      %{provider: :catalog, tool_id: "catalog.item.created", reason: :by_tool_id}
    ]

    assert [trigger, action] = search({Rankers, :with_refs, [ranked]})

    assert trigger.item.ref == @trigger_ref
    assert trigger.metadata.ranker == %{rank: 1, reason: :by_tool_id}
    assert action.item.ref == @action_ref
    refute Map.has_key?(action.metadata, :ranker)
  end

  test "map refs with only an id resolve by item id" do
    ranked = [%{"id" => "catalog.item.created"}]

    assert [%{item: %{ref: @trigger_ref}, metadata: %{ranker: %{rank: 1}}}, _action] =
             search({Rankers, :with_refs, [ranked]})
  end

  test "atom type refs keep their type" do
    ranked = [%{provider: "catalog", type: :trigger, id: "catalog.item.created"}]

    assert [%{item: %{ref: @trigger_ref}, metadata: %{ranker: %{rank: 1}}}, _action] =
             search({Rankers, :with_refs, [ranked]})
  end

  test "invalid rankers fall back to the unranked order with error metadata" do
    unranked = refs(Catalog.search_items("item", modules: @modules))

    for {ranker, expected_details} <- [
          {NoRankCallback, %{"exception" => "Elixir.ArgumentError"}},
          {123, %{"exception" => "Elixir.ArgumentError"}}
        ] do
      results = search(ranker)
      assert refs(results) == unranked

      for result <- results do
        assert %{status: :fallback, error: error} = result.metadata.ranker
        assert error.type == :execution_error
        assert Map.take(error.details, Map.keys(expected_details)) == expected_details
      end
    end
  end

  test "rankers that return a non-list result fall back with the returned value" do
    unranked = refs(Catalog.search_items("item", modules: @modules))
    results = search({Rankers, :invalid})

    assert refs(results) == unranked

    for result <- results do
      assert %{status: :fallback, error: error} = result.metadata.ranker
      assert error.message == "Catalog ranker returned an invalid result"
    end
  end

  test "ranks legacy tool search results by legacy refs" do
    results = Catalog.search_tools("item", modules: @modules)

    assert ["catalog.catalog.item.created", "catalog.catalog.item.get"] =
             results
             |> Ranker.apply("item", fn _query, _candidates -> ["catalog.item.created"] end)
             |> refs()
  end

  test "rankers over empty result lists return an empty list" do
    assert [] = Ranker.apply([], "item", fn _query, _candidates -> ["catalog.item.get"] end)
  end
end
