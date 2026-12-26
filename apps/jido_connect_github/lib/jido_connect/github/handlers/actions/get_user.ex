defmodule Jido.Connect.GitHub.Handlers.Actions.GetUser do
  @moduledoc false

  alias Jido.Connect.GitHub.Handlers.Actions.Support

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(_input, runtime) do
    with {:ok, client, token} <- Support.client_and_token(runtime),
         {:ok, user} <- client.get_user(token) do
      {:ok, %{user: user}}
    end
  end
end
