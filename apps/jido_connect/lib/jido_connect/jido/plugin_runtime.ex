defmodule Jido.Connect.JidoPluginRuntime do
  @moduledoc false

  alias Jido.Connect
  alias Jido.Connect.Authorization
  alias Jido.Connect.ConnectionSelector
  alias Jido.Connect.Jido.{ActionProjection, PluginProjection, SensorProjection, ToolAvailability}

  @spec filtered_actions(PluginProjection.t(), map()) :: [ActionProjection.t()]
  def filtered_actions(%PluginProjection{} = projection, config) do
    allowed = allowed_set(config, :allowed_actions)

    Enum.filter(projection.actions, fn action ->
      is_nil(allowed) or MapSet.member?(allowed, action.action_id)
    end)
  end

  @spec filtered_sensors(PluginProjection.t(), map()) :: [SensorProjection.t()]
  def filtered_sensors(%PluginProjection{} = projection, config) do
    allowed = allowed_set(config, :allowed_triggers)

    Enum.filter(projection.sensors, fn sensor ->
      is_nil(allowed) or MapSet.member?(allowed, sensor.trigger_id)
    end)
  end

  @spec subscriptions(PluginProjection.t(), map(), term()) :: [{module(), term()}]
  def subscriptions(%PluginProjection{} = projection, config, _context) do
    projection
    |> filtered_sensors(config)
    |> Enum.filter(&(&1.kind == :poll))
    |> Enum.map(fn sensor ->
      {sensor.module, sensor_config(config, sensor)}
    end)
  end

  @spec tool_availability(PluginProjection.t(), map()) :: [ToolAvailability.t()]
  def tool_availability(%PluginProjection{} = projection, config) do
    action_tools =
      Enum.map(projection.actions, fn action ->
        availability(action, config, :allowed_actions)
      end)

    sensor_tools =
      Enum.map(projection.sensors, fn sensor ->
        availability(sensor, config, :allowed_triggers)
      end)

    action_tools ++ sensor_tools
  end

  defp availability(operation, config, allowed_key) do
    tool = operation_id(operation)
    allowed = allowed_set(config, allowed_key)

    if allowed && not MapSet.member?(allowed, tool) do
      ToolAvailability.new!(%{tool: tool, state: :disabled_by_policy})
    else
      connection_tool_availability(operation, tool, config)
    end
  end

  defp connection_tool_availability(operation, tool, config) do
    connection = Map.get(config, :connection)
    connection_id = Map.get(config, :connection_id)
    raw_connection_selector = Map.get(config, :connection_selector)
    connection_selector = connection_selector(config)
    connection_resolver = Map.get(config, :connection_resolver)

    cond do
      match?(%Connect.Connection{}, connection) ->
        connection_availability(operation, connection, config)

      is_nil(connection_resolver) ->
        unresolved_availability(tool, connection_id, connection_selector, raw_connection_selector)

      is_binary(connection_id) ->
        resolved_availability(operation, tool, connection_id, connection_resolver, config)

      not is_nil(raw_connection_selector) ->
        selector = connection_selector || raw_connection_selector
        resolved_availability(operation, tool, selector, connection_resolver, config)

      true ->
        unresolved_availability(tool, connection_id, connection_selector, raw_connection_selector)
    end
  end

  defp resolved_availability(operation, tool, selector, connection_resolver, config) do
    case ConnectionSelector.resolve(selector, connection_resolver, operation, config) do
      {:ok, %Connect.Connection{} = resolved_connection} ->
        if connection_selector_matches?(selector, resolved_connection) do
          connection_availability(operation, resolved_connection, config)
        else
          connection_required(tool, selector)
        end

      {:error, %Connect.Error.AuthError{} = error} ->
        connection_required(tool, selector, error)

      {:error, %_{} = error} ->
        configuration_unavailable(tool, selector, error)

      _other ->
        connection_required(tool, selector)
    end
  end

  defp unresolved_availability(tool, connection_id, connection_selector, raw_connection_selector)
       when is_binary(connection_id) or not is_nil(raw_connection_selector) do
    connection_required(tool, connection_id || connection_selector || raw_connection_selector)
  end

  defp unresolved_availability(tool, _connection_id, _connection_selector, _raw_selector) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required
    })
  end

  defp connection_required(tool, connection_id, error) when is_binary(connection_id) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_id: connection_id,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end

  defp connection_required(tool, %ConnectionSelector{} = selector, error) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_id: selector.connection_id,
      connection_selector: selector,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end

  defp connection_required(tool, selector, error) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_selector: selector,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end

  defp connection_required(tool, connection_id) when is_binary(connection_id) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_id: connection_id
    })
  end

  defp connection_required(tool, %ConnectionSelector{} = selector) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_id: selector.connection_id,
      connection_selector: selector
    })
  end

  defp connection_required(tool, selector) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :connection_required,
      connection_selector: selector
    })
  end

  defp connection_selector(config) do
    case ConnectionSelector.normalize(Map.get(config, :connection_selector)) do
      {:ok, selector} -> selector
      :error -> nil
    end
  end

  defp connection_selector_matches?(%ConnectionSelector{} = selector, connection) do
    ConnectionSelector.matches_connection?(selector, connection)
  end

  defp connection_selector_matches?(_selector, _connection), do: true

  defp allowed_set(config, key) do
    case Map.get(config, key) do
      nil -> nil
      values when is_list(values) -> MapSet.new(values)
      values -> MapSet.new(List.wrap(values))
    end
  end

  defp sensor_config(config, sensor) do
    fallback = config_value(config, :trigger_config, %{})

    config
    |> config_value(:trigger_configs, %{})
    |> trigger_config_for(sensor)
    |> case do
      nil ->
        case trigger_config_for(fallback, sensor) do
          nil -> fallback
          config -> config
        end

      config ->
        config
    end
  end

  defp trigger_config_for(configs, sensor) when is_map(configs) do
    Map.get(configs, sensor.trigger_id) ||
      maybe_get(configs, existing_atom(sensor.trigger_id)) ||
      Map.get(configs, sensor.name) ||
      maybe_get(configs, existing_atom(sensor.name))
  end

  defp trigger_config_for(_configs, _sensor), do: nil

  defp maybe_get(_map, nil), do: nil
  defp maybe_get(map, key), do: Map.get(map, key)

  defp existing_atom(value) when is_binary(value) do
    String.to_existing_atom(value)
  rescue
    ArgumentError -> nil
  end

  defp config_value(config, key, default) when is_map(config) do
    Map.get(config, key, Map.get(config, Atom.to_string(key), default))
  end

  defp connection_availability(operation, %Connect.Connection{} = connection, config) do
    tool = operation_id(operation)

    case Authorization.connection_availability(operation, connection, %{},
           context: policy_context(config),
           policy: Map.get(config, :policy),
           policy_context: Map.get(config, :policy_context, %{})
         ) do
      {:available, _required_scopes} ->
        ToolAvailability.new!(%{tool: tool, state: :available, connection_id: connection.id})

      {:missing_scopes, missing_scopes} ->
        ToolAvailability.new!(%{
          tool: tool,
          state: :missing_scopes,
          connection_id: connection.id,
          missing_scopes: missing_scopes
        })

      :disabled_by_policy ->
        ToolAvailability.new!(%{
          tool: tool,
          state: :disabled_by_policy,
          connection_id: connection.id
        })

      :connection_required ->
        ToolAvailability.new!(%{
          tool: tool,
          state: :connection_required,
          connection_id: connection.id
        })

      {:configuration_error, error} ->
        ToolAvailability.new!(%{
          tool: tool,
          state: :configuration_error,
          connection_id: connection.id,
          metadata: %{error: Connect.Error.to_map(error)}
        })
    end
  end

  defp operation_id(%{action_id: action_id}), do: action_id
  defp operation_id(%{trigger_id: trigger_id}), do: trigger_id

  defp policy_context(config) do
    Map.get(config, :integration_context) || Map.get(config, :context)
  end

  defp configuration_unavailable(tool, connection_id, error) when is_binary(connection_id) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :configuration_error,
      connection_id: connection_id,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end

  defp configuration_unavailable(tool, %ConnectionSelector{} = selector, error) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :configuration_error,
      connection_id: selector.connection_id,
      connection_selector: selector,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end

  defp configuration_unavailable(tool, selector, error) do
    ToolAvailability.new!(%{
      tool: tool,
      state: :configuration_error,
      connection_selector: selector,
      metadata: %{error: Connect.Error.to_map(error)}
    })
  end
end
