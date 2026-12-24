defmodule Jido.Connect.Jido.PluginRuntimeTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{ConnectionSelector, Error, JidoPluginRuntime, RuntimeFixtures}
  alias Jido.Connect.Jido.ToolAvailability

  setup do
    {context, _lease} = RuntimeFixtures.context_and_lease()
    projection = %{RuntimeFixtures.plugin_projection() | sensors: []}
    {:ok, selector} = ConnectionSelector.per_actor(:demo, "tenant_1", "user_1", profile: :user)

    %{connection: context.connection, projection: projection, selector: selector}
  end

  defp auth_error, do: Error.auth("Connection revoked", reason: :connection_revoked)

  test "tools outside a single allowed id are disabled by policy", state do
    full_projection = RuntimeFixtures.plugin_projection()

    assert [
             %ToolAvailability{tool: "demo.repo.show", state: :available},
             %ToolAvailability{tool: "demo.repo.changed", state: :disabled_by_policy}
           ] =
             JidoPluginRuntime.tool_availability(full_projection, %{
               connection: state.connection,
               allowed_actions: "demo.repo.show",
               allowed_triggers: "demo.repo.other"
             })

    assert [%{action_id: "demo.repo.show"}] =
             JidoPluginRuntime.filtered_actions(full_projection, %{
               allowed_actions: "demo.repo.show"
             })
  end

  test "tools without a connection or selector require a connection", state do
    assert [%ToolAvailability{state: :connection_required, connection_id: nil} = availability] =
             JidoPluginRuntime.tool_availability(state.projection, %{})

    assert availability.connection_selector == nil

    assert [%ToolAvailability{state: :connection_required, connection_id: nil}] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_resolver: fn _selector -> flunk("resolver must not run") end
             })
  end

  test "a disconnected connection requires reconnection", state do
    connection = %{state.connection | status: :disconnected}

    assert [%ToolAvailability{state: :connection_required, connection_id: "conn_1"}] =
             JidoPluginRuntime.tool_availability(state.projection, %{connection: connection})
  end

  test "resolver auth errors are reported with the connection id or selector", state do
    resolver = fn _selector -> {:error, auth_error()} end

    assert [
             %ToolAvailability{
               state: :connection_required,
               connection_id: "conn_1",
               metadata: %{error: %{type: :auth_error, reason: :connection_revoked}}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_id: "conn_1",
               connection_resolver: resolver
             })

    selector = %{state.selector | connection_id: "conn_9"}

    assert [
             %ToolAvailability{
               state: :connection_required,
               connection_id: "conn_9",
               connection_selector: ^selector,
               metadata: %{error: %{reason: :connection_revoked}}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_selector: selector,
               connection_resolver: resolver
             })

    assert [
             %ToolAvailability{
               state: :connection_required,
               connection_id: nil,
               connection_selector: {:provider, :demo},
               metadata: %{error: %{reason: :connection_revoked}}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_selector: {:provider, :demo},
               connection_resolver: resolver
             })
  end

  test "resolvers that return no connection leave the tool unavailable", state do
    selector = state.selector

    assert [
             %ToolAvailability{
               state: :connection_required,
               connection_id: nil,
               connection_selector: ^selector,
               metadata: %{}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_selector: selector,
               connection_resolver: fn _selector -> nil end
             })
  end

  test "resolver failures with a selector are configuration errors", state do
    selector = state.selector
    resolver = fn _selector -> raise "resolver exploded" end

    assert [
             %ToolAvailability{
               state: :configuration_error,
               connection_selector: ^selector,
               metadata: %{error: %{type: :execution_error}}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_selector: selector,
               connection_resolver: resolver
             })

    assert [
             %ToolAvailability{
               state: :configuration_error,
               connection_id: nil,
               connection_selector: {:provider, :demo},
               metadata: %{error: %{type: :execution_error}}
             }
           ] =
             JidoPluginRuntime.tool_availability(state.projection, %{
               connection_selector: {:provider, :demo},
               connection_resolver: resolver
             })
  end

  test "subscriptions find per-trigger config by name or in the fallback config" do
    projection = RuntimeFixtures.plugin_projection()
    sensor_module = RuntimeFixtures.Integration.Sensors.RepoChanged

    assert [{^sensor_module, %{repo: "by-name"}}] =
             JidoPluginRuntime.subscriptions(
               projection,
               %{trigger_configs: %{demo_repo_changed: %{repo: "by-name"}}},
               %{}
             )

    assert [{^sensor_module, %{repo: "nested"}}] =
             JidoPluginRuntime.subscriptions(
               projection,
               %{"trigger_config" => %{"demo.repo.changed" => %{repo: "nested"}}},
               %{}
             )

    assert [{^sensor_module, %{repo: "fallback"}}] =
             JidoPluginRuntime.subscriptions(
               projection,
               %{trigger_configs: [:not_a_map], trigger_config: %{repo: "fallback"}},
               %{}
             )
  end
end
