defmodule Jido.Connect.HubSpot.Handlers.Actions.SearchCompanies do
  @moduledoc false

  alias Jido.Connect.HubSpot.Handlers.Actions.ResourceHelpers

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- ResourceHelpers.fetch_client(credentials),
         token <- ResourceHelpers.credential_token(credentials),
         {:ok, result} <- client.search_companies(normalize_input(input), token) do
      {:ok, build_result(result)}
    end
  end

  defp normalize_input(input) do
    input
    |> Map.put_new(:limit, 100)
    |> Map.put_new(:archived, false)
  end

  defp build_result(result) do
    base = %{
      companies: Enum.map(Map.get(result, :items, []), &ResourceHelpers.public_map/1)
    }

    case Map.get(result, :pagination) do
      nil -> base
      pagination -> Map.put(base, :pagination, ResourceHelpers.public_map(pagination))
    end
  end
end
