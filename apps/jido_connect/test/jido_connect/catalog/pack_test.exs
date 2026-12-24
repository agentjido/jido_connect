defmodule Jido.Connect.Catalog.PackTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{Item, Pack}
  alias Jido.Connect.CatalogFixtures.{Integration, OtherIntegration}
  alias Jido.Connect.Error.ValidationError

  @modules [Integration]

  defp item_refs(opts), do: opts |> Catalog.items() |> Enum.map(& &1.ref)

  describe "filter key validation" do
    test "rejects list filter entries that are not key/value pairs" do
      assert {:error, [%Zoi.Error{path: [:filters]}]} = Pack.new(%{id: :bad, filters: [:status]})

      pack = %Pack{id: :bad, filters: [type: :action], allowed_tools: [], metadata: %{}}
      assert {:ok, %Pack{id: "bad", filters: %{type: :action}}} = Pack.resolve_exact(pack)

      assert {:error,
              %ValidationError{
                reason: :unsupported_pack_filter,
                subject: :status,
                message: "Unsupported catalog pack filter"
              }} = Pack.resolve_exact(%{pack | filters: [:status]})
    end

    test "rejects filter keys that are neither atoms nor strings" do
      assert {:error, %ValidationError{reason: :unsupported_pack_filter, subject: 1}} =
               Pack.new(%{id: :bad, filters: %{1 => :action}})
    end

    test "rejects pack structs whose filters are not a map or list" do
      pack = %Pack{id: :bad, filters: "type=action", allowed_tools: [], metadata: %{}}

      assert {:error, %ValidationError{reason: :unsupported_pack_filter, subject: :filters}} =
               Pack.resolve_exact(pack)
    end
  end

  describe "reviewed provenance" do
    test "normalizes string filter keys" do
      pack = Pack.new!(%{id: :reader, filters: %{"type" => :action}, allowed_tools: ["a"]})

      assert Pack.reviewed_provenance(pack) == %{
               id: :reader,
               label: nil,
               description: nil,
               filters: %{type: :action},
               allowed_tools: ["a"]
             }
    end

    test "drops filters that are not a map or list" do
      pack = %Pack{id: :reader, filters: nil, allowed_tools: [], metadata: %{}}

      assert %{filters: %{}} = Pack.reviewed_provenance(pack)
      assert Pack.apply_filters([type: :trigger], pack) == [type: :trigger]
    end
  end

  describe "allowed tool references" do
    test "normalize provider/type/id tuples and item structs to stable refs" do
      [_action, trigger] = Catalog.items(modules: @modules)

      pack =
        Pack.new!(%{
          id: " reader ",
          allowed_tools: [{" catalog ", :action, " catalog.item.get "}, trigger]
        })

      assert {:ok, %Pack{id: "reader", allowed_tools: allowed}} = Pack.resolve_exact(pack)

      assert allowed == [
               "catalog:action:catalog.item.get",
               "catalog:trigger:catalog.item.created"
             ]

      assert item_refs(modules: @modules, pack: pack) == allowed
      assert %{allowed_tools: ^allowed} = Catalog.to_map(pack)
    end
  end

  describe "pack resolution" do
    test "resolves named packs from a map of pack attributes" do
      packs = %{
        "readers" => %{allowed_tools: ["catalog.item.get"]},
        "events" => Pack.new!(%{id: :events, allowed_tools: ["catalog.item.created"]})
      }

      assert item_refs(modules: @modules, pack: "readers", packs: packs) == [
               "catalog:action:catalog.item.get"
             ]

      assert item_refs(modules: @modules, pack: :events, packs: packs) == [
               "catalog:trigger:catalog.item.created"
             ]
    end

    test "resolves named packs with string attribute keys" do
      packs = [%{"id" => "readers", "allowed_tools" => ["catalog.item.get"]}]

      assert item_refs(modules: @modules, pack: "readers", packs: packs) == [
               "catalog:action:catalog.item.get"
             ]
    end

    test "returns invalid_pack for invalid named pack attributes" do
      packs = [%{id: :broken, filters: %{unknown_filter: true}}]

      assert {:error, %ValidationError{reason: :invalid_pack, subject: %{id: :broken}}} =
               Catalog.items_with_diagnostics(modules: @modules, pack: :broken, packs: packs)
    end

    test "requires an id for inline pack attributes" do
      inline = %{allowed_tools: ["catalog.item.get"]}

      assert {:error, %ValidationError{reason: :invalid_pack, subject: ^inline, details: details}} =
               Catalog.items_with_diagnostics(modules: @modules, pack: inline)

      assert [%{"path" => ["id"], "message" => "is required"}] = details.errors
    end

    test "returns invalid_pack for invalid inline pack attributes" do
      inline = %{id: :inline, filters: %{unknown_filter: true}}

      assert {:error, %ValidationError{reason: :invalid_pack, subject: ^inline}} =
               Catalog.search_items("item", modules: @modules, pack: inline)
    end
  end

  test "reviewed packs reject a reference that matches actions in two providers" do
    pack = Pack.new!(%{id: :reader, allowed_tools: ["catalog.item.get"]})

    assert {:error,
            %ValidationError{
              reason: :ambiguous_pack_action,
              subject: "catalog.item.get",
              details: %{pack: "reader"}
            }} = Catalog.reviewed_items([Integration, OtherIntegration], pack)

    exact = Pack.new!(%{id: :reader, allowed_tools: ["catalog:action:catalog.item.get"]})

    assert {:ok, [%Item{ref: "catalog:action:catalog.item.get"}]} =
             Catalog.reviewed_items([Integration, OtherIntegration], exact)
  end
end
