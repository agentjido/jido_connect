defmodule Jido.Connect.Trello.Handlers.Action do
  @moduledoc false

  alias Jido.Connect.Trello.RuntimeAdapter

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{action: %{id: action_id}} = runtime) do
    RuntimeAdapter.execute(action_id, input, runtime)
  end
end
