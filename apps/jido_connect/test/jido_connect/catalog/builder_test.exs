defmodule Jido.Connect.Catalog.BuilderTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{Builder, Entry, Item, Manifest, Tool, ToolEntry}
  alias Jido.Connect.CatalogFixtures.Integration
  alias Jido.Connect.PolicyRequirement

  defmodule ActionModule do
    @moduledoc false
  end

  defmodule SensorModule do
    @moduledoc false
  end

  defmodule PluginModule do
    @moduledoc false
  end

  defp spec(overrides \\ %{}), do: Map.merge(Integration.integration(), Map.new(overrides))

  defp projection(action_id, trigger_id) do
    %{
      module: PluginModule,
      actions: [%{action_id: action_id, module: ActionModule}],
      sensors: [%{trigger_id: trigger_id, module: SensorModule}]
    }
  end

  describe "entry and manifest" do
    test "entry/1 and manifest/1 build from the module spec without options" do
      assert Builder.entry(Integration) == Catalog.entry(Integration)

      assert %Manifest{
               id: :catalog,
               name: "Catalog",
               app: :jido_connect_catalog,
               package: :jido_connect_catalog,
               module: Integration,
               version: "1.2.3",
               status: :available,
               generated_modules: %{actions: [], sensors: [], plugin: nil},
               actions: [%Tool{id: "catalog.item.get", module: nil}],
               triggers: [%Tool{id: "catalog.item.created", module: nil}]
             } = Builder.manifest(Integration)
    end

    test "entry options override the status and version" do
      assert %Entry{status: :beta, version: "2.0.0"} =
               Builder.entry(Integration, status: :beta, version: "2.0.0")
    end

    test "manifest resolves generated modules from the projection" do
      manifest =
        Builder.manifest_from_spec(
          spec(),
          Integration,
          projection("catalog.item.get", "catalog.item.created")
        )

      assert manifest.generated_modules == %{
               actions: [ActionModule],
               sensors: [SensorModule],
               plugin: PluginModule
             }

      assert [%Tool{module: ActionModule}] = manifest.actions
      assert [%Tool{module: SensorModule}] = manifest.triggers
    end

    test "operations without a projected module have no generated module" do
      entry = Builder.entry_from_spec(spec(), Integration, projection("other", "other"))

      assert [%Tool{id: "catalog.item.get", module: nil}] = entry.actions
      assert [%Tool{id: "catalog.item.created", module: nil}] = entry.triggers
    end

    test "unknown or invalid package names fall back to the metadata package" do
      unknown = "jido_connect_package_that_is_never_an_atom"

      assert %Entry{package: :jido_connect_catalog, version: "1.2.3"} =
               Builder.entry_from_spec(spec(package: unknown), Integration, nil)

      assert %Entry{package: :jido_connect_catalog} =
               Builder.entry_from_spec(spec(package: 123), Integration, nil)

      assert %Entry{package: nil, version: nil} =
               Builder.entry_from_spec(spec(package: 123, metadata: %{}), Integration, nil)
    end
  end

  describe "items" do
    test "items/1 projects actions before triggers with stable refs" do
      assert [
               %Item{
                 ref: "catalog:action:catalog.item.get",
                 type: :action,
                 package: :jido_connect_catalog,
                 package_version: "1.2.3",
                 availability: :available,
                 auth_kinds: [:oauth2],
                 source: :curated,
                 policies: [%PolicyRequirement{id: :item_access}]
               },
               %Item{
                 ref: "catalog:trigger:catalog.item.created",
                 type: :trigger,
                 trigger_kind: :poll
               }
             ] = Builder.items(Integration)
    end

    test "item options set availability and the package version" do
      items = Builder.items(Integration, status: :deprecated, version: "3.0.0")

      for item <- items do
        assert item.availability == :deprecated
        assert item.package_version == "3.0.0"
        assert item.provider_metadata.status == :deprecated
        assert item.provider_metadata.version == "3.0.0"
      end
    end

    test "item status falls back to string metadata keys" do
      items =
        Builder.items_from_spec(
          spec(status: nil, metadata: %{"status" => :experimental}),
          Integration,
          nil
        )

      assert Enum.map(items, & &1.availability) == [:experimental, :experimental]
    end

    test "item policies include only declared policy requirements" do
      base = spec()

      [action, trigger] =
        Builder.items_from_spec(
          %{base | policies: base.policies ++ [:not_a_requirement]},
          Integration,
          nil
        )

      assert [%PolicyRequirement{id: :item_access}] = action.policies
      assert [%PolicyRequirement{id: :item_access}] = trigger.policies
    end

    test "item source follows metadata, MCP tags, and bridge flags" do
      cases = [
        {%{metadata: %{"source" => " partner "}}, :partner},
        {%{metadata: %{source: :openapi}}, :openapi},
        {%{tags: [:mcp]}, :mcp},
        {%{metadata: %{"bridge?" => true, "bridge_kind" => :graphql}}, :graphql},
        {%{metadata: %{bridge?: true}}, :mcp},
        {%{metadata: %{}}, :curated}
      ]

      for {overrides, source} <- cases do
        items = Builder.items_from_spec(spec(overrides), Integration, nil)
        assert Enum.map(items, & &1.source) == [source, source], inspect(overrides)
      end
    end
  end

  describe "tool_entries/1" do
    test "flattens actions and triggers with provider context" do
      entry = Builder.entry(Integration)

      assert [
               %ToolEntry{
                 provider: :catalog,
                 provider_name: "Catalog",
                 category: :test,
                 package: :jido_connect_catalog,
                 package_version: "1.2.3",
                 integration_module: Integration,
                 type: :action,
                 id: "catalog.item.get",
                 name: :get_item,
                 auth_profile: :user,
                 auth_profiles: [:user],
                 auth_kinds: [:oauth2],
                 policies: [:item_access],
                 scopes: ["read"],
                 source: :curated
               },
               %ToolEntry{
                 type: :trigger,
                 id: "catalog.item.created",
                 trigger_kind: :poll,
                 auth_kinds: [:oauth2]
               }
             ] = Builder.tool_entries(entry)
    end

    test "tool entry source follows entry metadata, MCP tags, and bridge flags" do
      cases = [
        {%{metadata: %{source: " partner "}}, :partner},
        {%{metadata: %{"source" => :openapi}}, :openapi},
        {%{tags: [:mcp]}, :mcp},
        {%{metadata: %{bridge?: true, bridge_kind: :graphql}}, :graphql},
        {%{metadata: %{bridge?: true}}, :mcp}
      ]

      for {overrides, source} <- cases do
        entry = Builder.entry_from_spec(spec(overrides), Integration, nil)
        assert Enum.map(Builder.tool_entries(entry), & &1.source) == [source, source]
      end
    end

    test "auth kinds come only from the tool's own auth profiles" do
      entry = Builder.entry(Integration)
      [action | _] = entry.actions
      entry = %{entry | actions: [%{action | auth_profiles: [:other_profile]}], triggers: []}

      assert [%ToolEntry{auth_kinds: []}] = Builder.tool_entries(entry)
    end
  end
end
