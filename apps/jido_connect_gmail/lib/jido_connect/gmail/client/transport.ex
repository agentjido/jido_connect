defmodule Jido.Connect.Gmail.Client.Transport do
  @moduledoc "Gmail API transport boundary."

  alias Jido.Connect.Google.Transport, as: GoogleTransport

  @base_url "https://gmail.googleapis.com"

  @doc "Builds a Gmail request with the supplied access token."
  @spec request(String.t()) :: Req.Request.t()
  def request(access_token) when is_binary(access_token) do
    GoogleTransport.request(access_token, base_url: base_url())
  end

  @doc "Returns the configured Gmail API endpoint."
  @spec base_url() :: String.t()
  def base_url do
    Application.get_env(:jido_connect_gmail, :gmail_api_base_url, @base_url)
  end

  defdelegate handle_error_response(response), to: GoogleTransport
  defdelegate invalid_success_response(message, body), to: GoogleTransport
end
