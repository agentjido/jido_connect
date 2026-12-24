defmodule Jido.Connect.MCP.Handlers.Actions.ListTools do
  @moduledoc false

  alias Jido.Connect.Error
  alias Jido.Connect.MCP.Runtime

  @spec run(map(), map()) :: {:ok, map()} | {:error, Error.error()}
  def run(input, opts), do: Runtime.list_tools(input, opts)
end
