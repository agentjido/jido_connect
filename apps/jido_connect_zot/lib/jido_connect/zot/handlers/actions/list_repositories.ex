defmodule Jido.Connect.Zot.Handlers.Actions.ListRepositories do
  @moduledoc false
  def run(input, runtime), do: Jido.Connect.Zot.Client.Repositories.list(runtime, input)
end
