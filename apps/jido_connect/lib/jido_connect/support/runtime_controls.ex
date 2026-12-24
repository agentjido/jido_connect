defmodule Jido.Connect.RuntimeControls do
  @moduledoc false

  @keys [:policy, :policy_context, :provider_client, :request_timeout_ms]

  @spec keys() :: [atom()]
  def keys, do: @keys

  @spec from_context(map()) :: map()
  def from_context(context) when is_map(context), do: Map.take(context, @keys)
end
