defmodule Jido.Connect.Google.Drive.Handlers.Actions.ListPermissions do
  @moduledoc false

  alias Jido.Connect.Google.Drive.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, result} <-
           client.list_permissions(normalize_input(input), Map.get(credentials, :access_token)) do
      {:ok,
       result
       |> Map.update(:permissions, [], fn permissions ->
         Enum.map(permissions, &public_map/1)
       end)}
    end
  end

  defp normalize_input(input) do
    input
    |> Map.put_new(:page_size, 100)
    |> Map.put_new(:supports_all_drives, false)
    |> Map.put_new(:use_domain_admin_access, false)
  end

  defp fetch_client(%{google_drive_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  defp public_map(struct) when is_struct(struct), do: struct |> Map.from_struct() |> public_map()
  defp public_map(map) when is_map(map), do: map
  defp public_map(value), do: value
end
