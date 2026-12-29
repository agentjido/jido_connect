defmodule Jido.Connect.Catalog.ApiTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.{Entry, Item, ItemDiscoveryResult, Pack, ToolEntry}
  alias Jido.Connect.CatalogFixtures
  alias Jido.Connect.CatalogFixtures.Integration
  alias Jido.Connect.Error.{AuthError, ValidationError}

  @modules [Integration]

  defmodule AllowPolicy do
    def authorize(_operation, _input, _context, _connection), do: :ok
  end

  defmodule ShrinkingIntegration do
    @moduledoc false

    # The first read returns the fixture spec. Later reads drop every
    # operation, so the catalog item no longer matches a runtime operation.
    def integration do
      reads = Process.get(:shrinking_integration_reads, 0)
      Process.put(:shrinking_integration_reads, reads + 1)
      spec = Integration.integration()

      if reads == 0, do: spec, else: %{spec | actions: [], triggers: []}
    end
  end

  defmodule FailingAfterFirstReadIntegration do
    @moduledoc false

    def integration do
      reads = Process.get(:failing_integration_reads, 0)
      Process.put(:failing_integration_reads, reads + 1)

      if reads == 0, do: Integration.integration(), else: raise("spec unavailable")
    end
  end

  describe "reviewed catalog argument validation" do
    test "rejects module arguments that are not atoms or lists" do
      pack = Pack.new!(%{id: :reader, allowed_tools: ["catalog.item.get"]})

      assert {:error,
              %ValidationError{
                reason: :invalid_reviewed_modules,
                subject: "Integration",
                message: "Reviewed catalog requires a list of exact integration modules"
              }} = Catalog.reviewed_descriptors("Integration", pack)

      assert {:error, %ValidationError{reason: :invalid_reviewed_modules, subject: %{}}} =
               Catalog.reviewed_items(%{}, pack)
    end

    test "requires at least one exact module" do
      assert {:error, %ValidationError{reason: :missing_reviewed_modules}} =
               Catalog.reviewed_items([], Pack.new!(%{id: :reader}))
    end

    test "returns the provider spec error for a module that cannot build its spec" do
      assert {:error, %ValidationError{reason: :invalid_integration, subject: module}} =
               Catalog.reviewed_items(
                 [Integration, CatalogFixtures.InvalidIntegration],
                 Pack.new!(%{id: :reader, allowed_tools: ["catalog.item.get"]})
               )

      assert module == CatalogFixtures.InvalidIntegration
    end

    test "rejects a pack that selects triggers through open filters" do
      assert {:error,
              %ValidationError{
                reason: :trigger_not_executable,
                subject: "catalog.item.created",
                details: %{provider: :catalog, pack: "everything"}
              }} = Catalog.reviewed_items(Integration, Pack.new!(%{id: :everything}))

      assert {:ok, [%Item{id: "catalog.item.get"}]} =
               Catalog.reviewed_items(
                 Integration,
                 Pack.new!(%{id: :actions_only, filters: %{type: :action}})
               )
    end
  end

  describe "item and tool listing" do
    test "filter/2 applies entry filters to supplied entries" do
      entries = Catalog.entries([Integration, CatalogFixtures.OtherIntegration])

      assert [%Entry{id: :other_catalog}] =
               Catalog.filter(entries, package: :jido_connect_other_catalog)

      assert [] = Catalog.filter(entries, tag: :missing_tag)
      assert length(Catalog.filter(entries, [])) == 2
    end

    test "accepts map options" do
      assert [%Item{ref: "catalog:action:catalog.item.get"}] =
               Catalog.items(%{modules: @modules, type: :action})

      assert [%ToolEntry{id: "catalog.item.created"}] =
               Catalog.tools(modules: @modules, type: :trigger)
    end

    test "an unknown pack empties items and returns the pack error with diagnostics" do
      assert [] = Catalog.items(modules: @modules, pack: :missing)

      assert {:error, %ValidationError{reason: :unknown_pack, subject: :missing}} =
               Catalog.items_with_diagnostics(modules: @modules, pack: :missing)

      assert {:error, %ValidationError{reason: :unknown_pack, subject: :missing}} =
               Catalog.search_tools("item", modules: @modules, pack: :missing)
    end

    # Each call without a :modules option builds the catalog for every
    # configured provider (all of them in the umbrella), so this checks the
    # item and search paths once each. The legacy tool functions delegate to
    # them and are covered with explicit modules.
    test "functions without options read the configured modules" do
      configured = Catalog.configured_modules()

      assert %ItemDiscoveryResult{items: items} = Catalog.items_with_diagnostics()
      assert items != [] == (configured != [])
      assert Enum.all?(items, &(&1.integration_module in configured))

      assert is_list(Catalog.search_items("zz-no-such-tool", :not_options))
    end

    test "lookups report unknown references" do
      assert {:error, %ValidationError{reason: :unknown_item, subject: "zz.no.such.tool"}} =
               Catalog.lookup_item("zz.no.such.tool", modules: @modules)

      assert {:error,
              %ValidationError{
                reason: :unknown_tool,
                message: "Unknown catalog tool",
                subject: "zz.no.such.tool"
              }} = Catalog.lookup_tool("zz.no.such.tool", modules: @modules)

      assert {:error, %ValidationError{reason: :unknown_tool}} =
               Catalog.describe_tool("zz.no.such.tool", modules: @modules)

      assert {:error, %ValidationError{reason: :unknown_item}} =
               Catalog.call_item("zz.no.such.tool", %{}, modules: @modules)

      assert {:error, %ValidationError{reason: :unknown_tool}} =
               Catalog.call_tool("zz.no.such.tool", %{}, modules: @modules)
    end
  end

  describe "call_item/3" do
    test "reports the input type for non-map input" do
      for {input, type} <- [
            {"text", :string},
            {:input, :atom},
            {1, :integer},
            {1.5, :float},
            {{:tuple}, :unknown}
          ] do
        assert {:error,
                %ValidationError{
                  reason: :invalid_item_invocation,
                  subject: "catalog.item.get",
                  details: %{input_type: ^type}
                }} = Catalog.call_item("catalog.item.get", input, modules: @modules)
      end
    end

    test "accepts map options for the item lookup" do
      assert {:error,
              %ValidationError{
                reason: :trigger_not_callable,
                subject: "catalog:trigger:catalog.item.created",
                details: %{provider: :catalog, type: :trigger, id: "catalog.item.created"}
              }} = Catalog.call_item("catalog.item.created", %{}, %{modules: @modules})
    end

    test "ignores options that are neither lists nor maps for the item lookup" do
      assert {:error, %ValidationError{reason: :unknown_item}} =
               Catalog.call_item("zz.no.such.tool", %{}, :not_options)
    end

    test "legacy call_tool keeps runtime errors that are not validation errors" do
      assert {:error, %AuthError{reason: :context_required}} =
               Catalog.call_tool("catalog.item.get", %{id: "item_1"}, modules: @modules)
    end
  end

  describe "tool_availability/1" do
    test "takes the connection from a context struct or a context map" do
      {context, _lease} = CatalogFixtures.context_and_lease()

      assert [
               %{tool: "catalog.item.get", state: :available, connection_id: "conn_catalog"},
               %{tool: "catalog.item.created", state: :available, connection_id: "conn_catalog"}
             ] =
               Catalog.tool_availability(modules: @modules, context: context, policy: AllowPolicy)

      assert [
               %{tool: "catalog.item.get", state: :available, connection_id: "conn_catalog"},
               %{tool: "catalog.item.created", state: :available}
             ] =
               Catalog.tool_availability(
                 modules: @modules,
                 context: %{connection: context.connection}
               )
    end

    test "accepts a single allowed action or trigger id" do
      assert [
               %{tool: "catalog.item.get", state: :connection_required},
               %{tool: "catalog.item.created", state: :disabled_by_policy}
             ] =
               Catalog.tool_availability(
                 modules: @modules,
                 allowed_actions: "catalog.item.get",
                 allowed_triggers: "other.trigger"
               )
    end

    test "reports operations denied by the host policy" do
      {context, _lease} = CatalogFixtures.context_and_lease()

      assert [
               %{
                 tool: "catalog.item.get",
                 state: :disabled_by_policy,
                 connection_id: "conn_catalog"
               },
               %{
                 tool: "catalog.item.created",
                 state: :disabled_by_policy,
                 connection_id: "conn_catalog"
               }
             ] =
               Catalog.tool_availability(
                 modules: @modules,
                 context: context,
                 policy: fn _operation, _input, _context, _connection -> :deny end
               )
    end

    test "reports invalid policy results as configuration errors" do
      {context, _lease} = CatalogFixtures.context_and_lease()

      assert [action, trigger] =
               Catalog.tool_availability(
                 modules: @modules,
                 context: context,
                 policy: fn _operation, _input, _context, _connection -> :maybe end
               )

      for availability <- [action, trigger] do
        assert availability.state == :configuration_error
        assert availability.connection_id == "conn_catalog"
        assert availability.metadata.error.message == "Policy returned an invalid value"
      end
    end

    test "reports operations missing from the current spec as configuration errors" do
      {context, _lease} = CatalogFixtures.context_and_lease()
      Process.delete(:shrinking_integration_reads)

      assert [action, trigger] =
               Catalog.tool_availability(
                 modules: [ShrinkingIntegration],
                 connection: context.connection
               )

      assert %{tool: "catalog.item.get", state: :configuration_error, connection_id: nil} =
               action

      assert action.metadata.error.reason == :unknown_action
      assert trigger.state == :configuration_error
      assert trigger.metadata.error.reason == :unknown_trigger
    end

    test "reports spec failures after projection as configuration errors" do
      {context, _lease} = CatalogFixtures.context_and_lease()
      Process.delete(:failing_integration_reads)

      assert [action, trigger] =
               Catalog.tool_availability(
                 modules: [FailingAfterFirstReadIntegration],
                 connection: context.connection
               )

      assert action.tool == "catalog.item.get"
      assert trigger.tool == "catalog.item.created"
      assert action.state == :configuration_error
      assert trigger.state == :configuration_error

      assert %{type: :execution_error, message: "Jido Connect callback raised"} =
               action.metadata.error

      assert action.metadata.error.details["exception"] == "Elixir.RuntimeError"
    end
  end
end
