defmodule Jido.Connect.PostHog.ScopeResolver do
  @moduledoc """
  Resolves PostHog API scopes.

  Each action maps to the narrowest set of PostHog scopes required.
  The resolver is consulted by the `access` block at runtime.
  """

  @scope_map %{
    "posthog.event.list" => ["events:read"],
    "posthog.event.get" => ["events:read"],
    "posthog.event.capture" => ["events:write"],
    "posthog.event.batch_capture" => ["events:write"],
    "posthog.person.list" => ["persons:read"],
    "posthog.person.get" => ["persons:read"],
    "posthog.insight.list" => ["insights:read"],
    "posthog.insight.get" => ["insights:read"],
    "posthog.feature_flag.evaluate" => ["feature_flags:read"],
    "posthog.feature_flag.list" => ["feature_flags:read"],
    "posthog.feature_flag.get" => ["feature_flags:read"],
    "posthog.query.run" => ["insights:read"]
  }

  # Real PostHog API scopes granted to `:oauth2_user` connections. Capture and
  # flag evaluation use the public project token and do not accept OAuth.
  @oauth_scope_map %{
    "posthog.event.list" => ["query:read"],
    "posthog.event.get" => ["query:read"],
    "posthog.person.list" => ["person:read"],
    "posthog.person.get" => ["person:read"],
    "posthog.insight.list" => ["insight:read"],
    "posthog.insight.get" => ["insight:read"],
    "posthog.feature_flag.list" => ["feature_flag:read"],
    "posthog.feature_flag.get" => ["feature_flag:read"],
    "posthog.query.run" => ["query:read"]
  }

  @doc """
  Returns the least-privilege PostHog scopes for the given operation.

  PostHog's `<object>:write` scope includes `<object>:read`, so an OAuth
  connection already holding the write scope satisfies a read requirement
  with it.
  """
  def required_scopes(operation, input, connection) do
    granted = if is_map(connection), do: Map.get(connection, :scopes) || [], else: []
    required_scopes(operation, input, connection, granted)
  end

  @doc "Resolves requirements against the scopes available for this invocation."
  def required_scopes(operation, _input, %{profile: :oauth2_user}, granted) do
    operation
    |> operation_id()
    |> then(&Map.get(@oauth_scope_map, &1, []))
    |> Enum.map(&granted_equivalent(&1, granted))
  end

  def required_scopes(operation, _input, _connection, _granted) do
    operation
    |> operation_id()
    |> then(&Map.get(@scope_map, &1, []))
  end

  defp granted_equivalent(scope, granted) do
    with false <- scope in granted,
         [object, "read"] <- String.split(scope, ":"),
         write = object <> ":write",
         true <- write in granted do
      write
    else
      _other -> scope
    end
  end

  defp operation_id(%{id: id}), do: id
  defp operation_id(%{action_id: action_id}), do: action_id
  defp operation_id(_operation), do: nil
end
