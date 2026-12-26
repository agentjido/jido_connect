defmodule Jido.Connect.Things.RuntimeContext do
  @moduledoc false

  alias Jido.Connect.Context

  @runtime_key :jido_connect_things_runtime

  @spec fetch(Context.t()) :: map()
  def fetch(%Context{} = context), do: Map.get(context.metadata, @runtime_key, %{})

  @spec put(Context.t(), map()) :: Context.t()
  def put(%Context{} = context, runtime) do
    %{context | metadata: Map.put(context.metadata, @runtime_key, runtime)}
  end
end
