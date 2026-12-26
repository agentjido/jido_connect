defmodule Jido.Connect.MicrosoftOutlook.Handlers.Actions.SendMessage do
  @moduledoc false

  alias Jido.Connect.Microsoft.Transport
  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions.MessageBody

  @doc """
  Sends a new mail message directly (not via draft).

  POST /me/sendMail with a JSON envelope containing the message.
  Returns 202 Accepted with no body on success.
  To retrieve the sent message, we return a confirmation without the full message.
  """
  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: %{access_token: access_token}})
      when is_binary(access_token) do
    body = MessageBody.envelope(input)
    request = Transport.request(access_token)

    case Transport.request(request, :post, url: "/me/sendMail", json: body) do
      {:ok, %{status: 202}} ->
        {:ok, %{sent: true}}

      {:ok, %{status: status}} when status in 200..299 ->
        {:ok, %{sent: true}}

      {:ok, response} ->
        Transport.handle_error_response({:ok, response},
          message: "Failed to send Outlook message"
        )

      {:error, _reason} = error ->
        Transport.handle_error_response(error, message: "Failed to send Outlook message")
    end
  end

  def run(_input, _context), do: {:error, :missing_access_token}
end
