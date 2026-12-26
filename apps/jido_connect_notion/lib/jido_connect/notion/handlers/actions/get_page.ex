defmodule Jido.Connect.Notion.Handlers.Actions.GetPage do
  @moduledoc false

  alias Jido.Connect.Notion.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, page} <-
           client.get_page(
             Map.fetch!(input, :page_id),
             Map.get(credentials, :api_key) || Map.get(credentials, :access_token)
           ) do
      {:ok, %{page: page}}
    end
  end

  defp fetch_client(%{notion_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}
end
