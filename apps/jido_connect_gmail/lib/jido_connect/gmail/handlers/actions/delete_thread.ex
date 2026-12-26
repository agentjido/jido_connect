defmodule Jido.Connect.Gmail.Handlers.Actions.DeleteThread do
  @moduledoc false

  alias Jido.Connect.Gmail.Handlers.Actions.Mutation

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, input} <- Mutation.normalize_required_id(input, :thread_id) do
      Mutation.run_client(input, credentials, :delete_thread, :result)
    end
  end
end
