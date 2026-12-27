defmodule Jido.Connect.Zot.Handlers.Actions.ListTags do
  @moduledoc false
  def run(input, runtime), do: Jido.Connect.Zot.Client.Repositories.tags(runtime, input)
end
