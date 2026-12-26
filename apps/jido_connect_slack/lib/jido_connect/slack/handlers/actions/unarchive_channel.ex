defmodule Jido.Connect.Slack.Handlers.Actions.UnarchiveChannel do
  @moduledoc false

  alias Jido.Connect.{Data, Error}

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with {:ok, client} <- fetch_client(credentials),
         {:ok, result} <-
           client.unarchive_conversation(
             Map.take(input, [:channel]),
             Map.get(credentials, :access_token)
           ) do
      {:ok, %{channel: Data.get(result, :channel, Data.get(input, :channel))}}
    end
  end

  defp fetch_client(%{slack_client: client}) when is_atom(client), do: {:ok, client}

  defp fetch_client(_credentials) do
    {:error, Error.config("Slack client module is required", key: :slack_client)}
  end
end
