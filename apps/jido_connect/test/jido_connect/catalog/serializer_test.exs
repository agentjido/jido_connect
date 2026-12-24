defmodule Jido.Connect.Catalog.SerializerTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{Builder, ItemSearchResult}
  alias Jido.Connect.CatalogFixtures.Integration

  defmodule ActionModule do
    @moduledoc false
  end

  defmodule PluginModule do
    @moduledoc false
  end

  test "manifest maps render modules as strings and keep tool metadata" do
    projection = %{
      module: PluginModule,
      actions: [%{action_id: "catalog.item.get", module: ActionModule}],
      sensors: []
    }

    map =
      Integration.integration()
      |> Builder.manifest_from_spec(Integration, projection)
      |> Catalog.to_map()

    assert %{
             id: :catalog,
             name: "Catalog",
             app: :jido_connect_catalog,
             package: :jido_connect_catalog,
             module: "Jido.Connect.CatalogFixtures.Integration",
             version: "1.2.3",
             status: :available,
             category: :test,
             tags: [:catalog_test],
             visibility: :public,
             docs: ["https://example.test/docs"],
             auth_profiles: [
               %{
                 id: :user,
                 kind: :oauth2,
                 label: "User OAuth",
                 credential_fields: [:access_token],
                 lease_fields: [:access_token]
               }
             ],
             actions: [
               %{
                 id: "catalog.item.get",
                 module: "Jido.Connect.Catalog.SerializerTest.ActionModule",
                 source: :curated
               }
             ],
             triggers: [%{id: "catalog.item.created", module: nil, trigger_kind: :poll}],
             generated_modules: %{
               actions: ["Jido.Connect.Catalog.SerializerTest.ActionModule"],
               sensors: [],
               plugin: "Jido.Connect.Catalog.SerializerTest.PluginModule"
             },
             metadata: %{package: :jido_connect_catalog, version: "1.2.3"}
           } = map

    assert [%{provider: :catalog} | _] = map.capabilities
    assert {:ok, _json} = Jason.encode(map)
  end

  test "entry maps serialize named schemas with JSON-safe fields and metadata" do
    field = Connect.Field.new!(%{name: :id, type: :string, required?: true})

    named =
      Connect.NamedSchema.new!(%{
        id: :item,
        label: "Item",
        description: "One item",
        fields: [field],
        zoi_schema: Connect.zoi_schema_from_fields([field]),
        metadata: %{range: {1, 10}}
      })

    spec = %{Integration.integration() | schemas: [named]}

    assert %{
             schemas: [
               %{
                 id: :item,
                 label: "Item",
                 description: "One item",
                 fields: [%{name: :id, type: :string, required?: true}],
                 metadata: %{range: [1, 10]}
               }
             ]
           } = spec |> Builder.entry_from_spec(Integration, nil) |> Catalog.to_map()
  end

  test "item search results serialize the item and ranking fields" do
    assert [%ItemSearchResult{} = result | _rest] =
             Catalog.search_items("get", modules: [Integration])

    result = %{result | metadata: %{ranker: %{rank: 1, pair: {:a, :b}}}}

    assert Catalog.to_map(result) == %{
             item: Catalog.to_map(result.item),
             score: result.score,
             matched_fields: result.matched_fields,
             metadata: %{ranker: %{rank: 1, pair: [:a, :b]}}
           }

    assert Catalog.to_map(result).item.ref == "catalog:action:catalog.item.get"
  end
end
