defmodule Jido.Connect.Google.Analytics.Client.Response do
  @moduledoc "Google Analytics response handling."

  alias Jido.Connect.Google.Analytics.{Client.Transport, Normalizer}

  @doc "Normalizes the metadata response and reports Google Analytics API errors."
  @spec handle_metadata_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_metadata_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.metadata/1, "Google Analytics metadata response was invalid")
  end

  def handle_metadata_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Analytics metadata response was invalid", body)
  end

  def handle_metadata_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the report response and reports Google Analytics API errors."
  @spec handle_report_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.report/1, "Google Analytics report response was invalid")
  end

  def handle_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Analytics report response was invalid", body)
  end

  def handle_report_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the batch report response and reports Google Analytics API errors."
  @spec handle_batch_report_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_batch_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      &Normalizer.batch_report/1,
      "Google Analytics batch report response was invalid"
    )
  end

  def handle_batch_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Analytics batch report response was invalid", body)
  end

  def handle_batch_report_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the realtime report response and reports Google Analytics API errors."
  @spec handle_realtime_report_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_realtime_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      &Normalizer.report/1,
      "Google Analytics realtime report response was invalid"
    )
  end

  def handle_realtime_report_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Analytics realtime report response was invalid",
      body
    )
  end

  def handle_realtime_report_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the property summaries response and reports Google Analytics API errors."
  @spec handle_property_summaries_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_property_summaries_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      &Normalizer.property_summaries/1,
      "Google Analytics property summaries response was invalid"
    )
  end

  def handle_property_summaries_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Analytics property summaries response was invalid",
      body
    )
  end

  def handle_property_summaries_response(response), do: Transport.handle_error_response(response)

  defp normalize_one(body, normalizer, message) do
    case normalizer.(body) do
      {:ok, item} -> {:ok, item}
      {:error, _error} -> Transport.invalid_success_response(message, body)
    end
  end
end
