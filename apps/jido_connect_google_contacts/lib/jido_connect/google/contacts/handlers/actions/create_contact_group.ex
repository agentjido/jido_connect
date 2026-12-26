defmodule Jido.Connect.Google.Contacts.Handlers.Actions.CreateContactGroup do
  @moduledoc false

  alias Jido.Connect.Google.Contacts.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, group} <- client.create_contact_group(input, Map.get(credentials, :access_token)) do
      {:ok, %{group: public_map(group)}}
    end
  end

  defp fetch_client(%{google_contacts_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  defp public_map(struct) when is_struct(struct), do: struct |> Map.from_struct() |> public_map()
  defp public_map(map) when is_map(map), do: map
  defp public_map(value), do: value
end
