defmodule Jido.Connect.Google.Sheets.Handlers.Actions.RenameSheet do
  @moduledoc false

  alias Jido.Connect.Google.Sheets.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, sheet} <- client.rename_sheet(input, Map.get(credentials, :access_token)) do
      {:ok, %{sheet: public_map(sheet)}}
    end
  end

  defp fetch_client(%{google_sheets_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  defp public_map(struct) when is_struct(struct), do: struct |> Map.from_struct() |> public_map()
  defp public_map(map) when is_map(map), do: map
end
