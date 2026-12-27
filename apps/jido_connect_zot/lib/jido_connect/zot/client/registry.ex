defmodule Jido.Connect.Zot.Client.Registry do
  @moduledoc false
  alias Jido.Connect.Zot.Client.Transport

  def ping(runtime) do
    with {:ok, _} <- Transport.request(runtime, :get, "/v2/") |> Transport.expect([200], :get),
         do: {:ok, %{reachable: true}}
  end
end
