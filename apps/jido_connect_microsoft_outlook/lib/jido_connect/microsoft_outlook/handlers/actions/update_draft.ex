defmodule Jido.Connect.MicrosoftOutlook.Handlers.Actions.UpdateDraft do
  @moduledoc false

  alias Jido.Connect.Microsoft.Transport
  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions.MessageBody
  alias Jido.Connect.MicrosoftOutlook.Normalizer

  @doc """
  Updates an existing draft message.

  PATCH /me/messages/{draft_id} with a JSON body containing updated fields.
  """
  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: %{access_token: access_token}})
      when is_binary(access_token) do
    case Map.get(input, :draft_id) do
      nil ->
        {:error, :draft_id_required}

      draft_id ->
        body = MessageBody.draft(input)
        request = Transport.request(access_token)

        case Transport.request(request, :patch,
               url: "/me/messages/#{draft_id}",
               json: body
             ) do
          {:ok, %{status: 200, body: response_body}} when is_map(response_body) ->
            normalize(response_body)

          {:ok, response} ->
            Transport.handle_error_response({:ok, response},
              message: "Failed to update Outlook draft"
            )

          {:error, _reason} = error ->
            Transport.handle_error_response(error, message: "Failed to update Outlook draft")
        end
    end
  end

  def run(_input, _context), do: {:error, :missing_access_token}

  defp normalize(body) do
    case Normalizer.message(body) do
      {:ok, message} -> {:ok, %{draft: message}}
      {:error, _reason} = error -> error
    end
  end
end
