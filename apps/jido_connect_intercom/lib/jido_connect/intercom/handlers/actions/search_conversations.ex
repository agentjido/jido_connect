defmodule Jido.Connect.Intercom.Handlers.Actions.SearchConversations do
  @moduledoc false

  alias Jido.Connect.Intercom.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         token <- Client.credential_token(credentials),
         {:ok, result} <-
           client.search_conversations(input.query, token,
             per_page: Map.get(input, :per_page),
             starting_after: Map.get(input, :starting_after)
           ) do
      {:ok, result}
    end
  end

  defp fetch_client(%{intercom_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}
end
