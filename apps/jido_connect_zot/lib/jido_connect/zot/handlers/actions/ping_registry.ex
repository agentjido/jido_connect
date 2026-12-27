defmodule Jido.Connect.Zot.Handlers.Actions.PingRegistry do
  @moduledoc false
  def run(_input, runtime), do: Jido.Connect.Zot.Client.Registry.ping(runtime)
end
