defmodule Jido.Connect.Gmail.Handlers.Actions.ListLabels do
  @moduledoc false

  alias Jido.Connect.Gmail.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, result} <- client.list_labels(input, Map.get(credentials, :access_token)) do
      {:ok, %{labels: Enum.map(Map.get(result, :labels, []), &public_map/1)}}
    end
  end

  defp fetch_client(%{gmail_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  defp public_map(struct) when is_struct(struct), do: struct |> Map.from_struct() |> public_map()
  defp public_map(map) when is_map(map), do: map
  defp public_map(value), do: value
end
