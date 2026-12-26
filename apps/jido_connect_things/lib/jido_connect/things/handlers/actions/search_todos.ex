defmodule Jido.Connect.Things.Handlers.Actions.SearchTodos do
  @moduledoc false

  alias Jido.Connect.Things.{Query, ReadBoundary, RuntimeContext}

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{context: context, credential_lease: lease}) when is_map(input) do
    runtime = RuntimeContext.fetch(context)

    with {:ok, state} <- ReadBoundary.state(context, lease) do
      Query.search(state, input, today: Map.get(runtime, :today, Date.utc_today()))
    end
  end
end
