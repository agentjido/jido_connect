defmodule Jido.Connect.Catalog.DiscoveryTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{Builder, Discovery, DiscoveryResult, Entry, Filter, ToolEntry}
  alias Jido.Connect.CatalogFixtures.{Integration, OtherIntegration}

  test "discovery accepts module names as strings with or without the Elixir prefix" do
    modules = [
      "Elixir.Jido.Connect.CatalogFixtures.Integration",
      "Jido.Connect.CatalogFixtures.OtherIntegration",
      Integration
    ]

    assert [%Entry{module: Integration}, %Entry{module: OtherIntegration}] =
             Catalog.discover(modules: modules)
  end

  test "discovery skips entries that are not module names" do
    assert [%Entry{module: Integration}] = Catalog.discover(modules: [123, %{}, Integration])
  end

  test "zero-argument discovery reads the configured modules" do
    assert Discovery.discover() == Discovery.discover(modules: Discovery.configured_modules())

    assert %DiscoveryResult{} = result = Discovery.discover_with_diagnostics()
    assert result == Discovery.discover_with_diagnostics([])
  end

  test "entry scope filters match scopes declared only by triggers" do
    spec = Integration.integration()
    [auth] = spec.auth_profiles
    [action] = spec.actions

    spec = %{
      spec
      | auth_profiles: [%{auth | scopes: []}],
        actions: [%{action | scopes: []}]
    }

    entry = Builder.entry_from_spec(spec, Integration, nil)

    assert [^entry] = Catalog.filter([entry], scope: "read")
    assert [] = Catalog.filter([entry], scope: "write")
  end

  test "item filters match the operation auth profile and scope" do
    assert ["catalog.item.get", "catalog.item.created"] =
             [modules: [Integration], auth_profile: "user", scope: :read]
             |> Catalog.items()
             |> Enum.map(& &1.id)

    assert [] = Catalog.items(modules: [Integration], auth_profile: :other_profile)
    assert [] = Catalog.items(modules: [Integration], scope: "write")
  end

  test "tool entry filters apply tool-level fields" do
    tools = Builder.tool_entries(Builder.entry(Integration))

    assert [%ToolEntry{id: "catalog.item.created"}] =
             Filter.tool_entries(tools, type: "trigger", verb: :watch)

    assert [%ToolEntry{id: "catalog.item.get"}] =
             Filter.tool_entries(tools,
               provider: :catalog,
               auth_kind: :oauth2,
               auth_profile: :user,
               scope: "read",
               tool_tag: "read_model",
               tool: "catalog.item.get"
             )

    assert [] = Filter.tool_entries(tools, auth_profile: "never_existing_profile_name")
    assert tools == Filter.tool_entries(tools, [])
  end
end
