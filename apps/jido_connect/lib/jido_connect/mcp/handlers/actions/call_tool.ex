defmodule Jido.Connect.MCP.Handlers.Actions.CallTool do
  @moduledoc false

  alias Jido.Connect.Error
  alias Jido.Connect.MCP.Runtime

  @spec run(map(), map()) :: {:ok, map()} | {:error, Error.error()}
  def run(input, opts), do: Runtime.call_tool(input, opts)
end
