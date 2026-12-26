defmodule Jido.Connect.Confluence.Handlers.Actions.Support do
  @moduledoc false

  alias Jido.Connect.Confluence.Client

  def call(runtime, fun) when is_function(fun, 2) do
    client = Client.resolve(runtime)

    with {:ok, request} <- Client.request_context(runtime) do
      fun.(client, request)
    end
  end
end
