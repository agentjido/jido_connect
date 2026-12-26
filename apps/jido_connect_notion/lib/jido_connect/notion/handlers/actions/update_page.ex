defmodule Jido.Connect.Notion.Handlers.Actions.UpdatePage do
  @moduledoc false

  alias Jido.Connect.Notion.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, page} <-
           client.update_page(
             Map.fetch!(input, :page_id),
             input,
             Map.get(credentials, :api_key)
           ) do
      {:ok, %{page: page}}
    end
  end

  defp fetch_client(%{notion_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}
end
