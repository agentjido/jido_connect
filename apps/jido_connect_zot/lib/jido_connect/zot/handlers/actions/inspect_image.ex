defmodule Jido.Connect.Zot.Handlers.Actions.InspectImage do
  @moduledoc false
  def run(input, runtime), do: Jido.Connect.Zot.Client.Images.inspect(runtime, input)
end
