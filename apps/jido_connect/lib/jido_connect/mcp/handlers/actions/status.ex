defmodule Jido.Connect.MCP.Handlers.Actions.Status do
  @moduledoc false

  alias Jido.Connect.Error
  alias Jido.Connect.MCP.Runtime

  @spec run(map(), map()) :: {:ok, map()} | {:error, Error.error()}
  def run(input, opts), do: Runtime.read_operation(:status, input, opts)
end
