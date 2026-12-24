defmodule Jido.Connect.MCP.Handlers.Actions.ListPrompts do
  @moduledoc false

  alias Jido.Connect.Error
  alias Jido.Connect.MCP.Runtime

  @spec run(map(), map()) :: {:ok, map()} | {:error, Error.error()}
  def run(input, opts), do: Runtime.read_operation(:list_prompts, input, opts)
end
