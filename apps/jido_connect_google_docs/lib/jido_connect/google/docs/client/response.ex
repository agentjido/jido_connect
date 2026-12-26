defmodule Jido.Connect.Google.Docs.Client.Response do
  @moduledoc "Google Docs response handling."

  alias Jido.Connect.Google.Docs.Client.Transport
  alias Jido.Connect.Google.Docs.Normalizer

  @doc "Parses the returned document or normalizes a provider error."
  @spec handle_document_response(term()) ::
          {:ok, Jido.Connect.Google.Docs.Document.t()}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_document_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.document(body) do
      {:ok, document} ->
        {:ok, document}

      {:error, _error} ->
        Transport.invalid_success_response("Google Docs document response was invalid", body)
    end
  end

  def handle_document_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Docs document response was invalid", body)
  end

  def handle_document_response(response), do: Transport.handle_error_response(response)

  @doc "Parses the batch replies or normalizes a provider error."
  @spec handle_batch_update_response(term()) ::
          {:ok, map()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.batch_update_result(body) do
      {:ok, result} ->
        {:ok, result}

      {:error, _error} ->
        Transport.invalid_success_response("Google Docs batch update response was invalid", body)
    end
  end

  def handle_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Docs batch update response was invalid", body)
  end

  def handle_batch_update_response(response), do: Transport.handle_error_response(response)
end
