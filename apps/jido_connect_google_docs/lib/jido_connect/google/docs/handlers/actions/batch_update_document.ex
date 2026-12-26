defmodule Jido.Connect.Google.Docs.Handlers.Actions.BatchUpdateDocument do
  @moduledoc false

  alias Jido.Connect.{Error, Google.Docs.BatchUpdateRequest, Google.Docs.Client}

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    with :ok <- validate_requests(input),
         {:ok, client} <- fetch_client(credentials),
         {:ok, result} <-
           client.batch_update(input, Map.get(credentials, :access_token)) do
      {:ok, normalize_result(result)}
    end
  end

  defp validate_requests(%{requests: requests}) do
    case BatchUpdateRequest.validate_requests(requests) do
      :ok ->
        :ok

      {:error, :empty_requests} ->
        {:error,
         Error.validation("Batch update requests must not be empty",
           reason: :invalid_batch_update_requests,
           details: %{expected: "non-empty list"}
         )}

      {:error, {:too_many_requests, count, max}} ->
        {:error,
         Error.validation("Batch update request count exceeds limit",
           reason: :invalid_batch_update_requests,
           details: %{max_requests: max, request_count: count}
         )}

      {:error, {:invalid_request, index, message}} ->
        {:error,
         Error.validation("Invalid batch update request",
           reason: :invalid_batch_update_request,
           details: %{index: index, message: message}
         )}

      {:error, {:unsupported_operation, index, operation}} ->
        {:error,
         Error.validation("Unsupported batch update operation",
           reason: :unsupported_batch_update_operation,
           details: %{index: index, operation: operation}
         )}

      {:error, :not_a_list} ->
        {:error,
         Error.validation("Batch update requests must be a list",
           reason: :invalid_batch_update_requests,
           details: %{expected: :list}
         )}
    end
  end

  defp validate_requests(_input) do
    {:error,
     Error.validation("Batch update requests field is required",
       reason: :invalid_batch_update_requests,
       details: %{expected: "requests field present"}
     )}
  end

  defp fetch_client(%{google_docs_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  # Google's response carries the document ID, one reply per request and the
  # write control with the document's new revision. `document` is present only
  # when a response embeds one, which Google's batchUpdate response does not.
  defp normalize_result(result) do
    result
    |> Map.take([:document_id, :write_control, :document])
    |> Map.put(:replies, Map.get(result, :replies, []))
  end
end
