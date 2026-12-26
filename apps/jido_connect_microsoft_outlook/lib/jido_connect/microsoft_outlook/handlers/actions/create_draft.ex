defmodule Jido.Connect.MicrosoftOutlook.Handlers.Actions.CreateDraft do
  @moduledoc false

  alias Jido.Connect.Microsoft.Transport
  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions.MessageBody
  alias Jido.Connect.MicrosoftOutlook.Normalizer

  @doc """
  Creates a new draft message in the authenticated user's mailbox.

  POST /me/messages with a JSON body containing subject, body, and recipients.
  The message is created as a draft (isDraft: true) by default.
  """
  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: %{access_token: access_token}})
      when is_binary(access_token) do
    body = MessageBody.draft(input)
    request = Transport.request(access_token)

    case Transport.request(request, :post, url: "/me/messages", json: body) do
      {:ok, %{status: 201, body: response_body}} when is_map(response_body) ->
        normalize_response(response_body, :draft)

      {:ok, %{status: 200, body: response_body}} when is_map(response_body) ->
        normalize_response(response_body, :draft)

      {:ok, response} ->
        Transport.handle_error_response({:ok, response},
          message: "Failed to create Outlook draft"
        )

      {:error, _reason} = error ->
        Transport.handle_error_response(error, message: "Failed to create Outlook draft")
    end
  end

  def run(_input, _context), do: {:error, :missing_access_token}

  defp normalize_response(response_body, key) do
    case Normalizer.message(response_body) do
      {:ok, message} -> {:ok, %{key => message}}
      {:error, _reason} = error -> error
    end
  end
end
