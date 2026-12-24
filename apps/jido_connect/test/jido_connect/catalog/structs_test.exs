defmodule Jido.Connect.Catalog.StructsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog

  alias Jido.Connect.Catalog.{
    AuthProfileSummary,
    Builder,
    Diagnostic,
    DiscoveryResult,
    Entry,
    Item,
    ItemDiscoveryResult,
    ItemSearchResult,
    Manifest,
    Plugin,
    Tool,
    ToolDescriptor,
    ToolEntry,
    ToolSearchResult
  }

  alias Jido.Connect.CatalogFixtures.Integration

  @modules [Integration]

  defp built_structs do
    entry = Builder.entry(Integration)
    [item | _] = Catalog.items(modules: @modules)
    [item_result | _] = Catalog.search_items("get", modules: @modules)
    [tool_result | _] = Catalog.search_tools("get", modules: @modules)

    diagnostic =
      Diagnostic.new!(%{module: Integration, reason: :entry_failed, message: "failed"})

    [
      entry,
      hd(entry.auth_profiles),
      hd(entry.actions),
      Builder.manifest(Integration),
      item,
      item_result,
      tool_result,
      ToolEntry.from_item(item),
      ToolDescriptor.from_item(item),
      diagnostic,
      DiscoveryResult.new!(%{entries: [entry], diagnostics: [diagnostic]}),
      ItemDiscoveryResult.new!(%{items: [item], diagnostics: [diagnostic]})
    ]
  end

  test "new/1 and schema/0 round-trip every built catalog struct" do
    for %module{} = struct <- built_structs() do
      attrs = Map.from_struct(struct)

      assert {:ok, ^struct} = module.new(attrs), inspect(module)
      assert {:ok, ^struct} = Zoi.parse(module.schema(), attrs), inspect(module)
    end
  end

  test "new/1 returns errors for missing required fields" do
    for module <- [
          AuthProfileSummary,
          Diagnostic,
          Entry,
          Item,
          ItemSearchResult,
          Manifest,
          Tool,
          ToolDescriptor,
          ToolEntry,
          ToolSearchResult
        ] do
      assert {:error, [_ | _]} = module.new(%{}), inspect(module)
    end

    assert {:error, [_ | _]} = Diagnostic.new(%{module: Integration, reason: "not an atom"})
  end

  test "result containers default to empty lists" do
    assert {:ok, %DiscoveryResult{entries: [], diagnostics: []}} = DiscoveryResult.new(%{})
    assert {:ok, %ItemDiscoveryResult{items: [], diagnostics: []}} = ItemDiscoveryResult.new(%{})
  end

  test "item lookup accepts an item struct as the reference" do
    [item, _trigger] = Catalog.items(modules: @modules)

    assert {:ok, ^item} = Catalog.lookup_item(item, modules: @modules)
    assert Item.legacy_ref(item) == "catalog.catalog.item.get"
  end

  test "plugin_spec/0 lists the catalog actions without configuration" do
    assert Plugin.plugin_spec() == %{
             module: Plugin,
             name: "jido_connect_catalog",
             actions: Plugin.actions()
           }
  end
end
