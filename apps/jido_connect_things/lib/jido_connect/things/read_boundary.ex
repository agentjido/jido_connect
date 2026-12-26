defmodule Jido.Connect.Things.ReadBoundary do
  @moduledoc false

  alias Jido.Connect.Things.{Client, Reader, RuntimeContext}

  @spec state(map(), map()) :: {:ok, map()} | {:error, term()}
  def state(context, lease) do
    runtime = RuntimeContext.fetch(context)

    with {:ok, client} <- Client.from_runtime(context, lease, runtime),
         {:ok, account, history} <- Reader.snapshot(client) do
      Reader.load_state(client, account, history)
    end
  end
end
