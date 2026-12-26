defmodule Jido.Connect.Google.Forms.Client.Response do
  @moduledoc "Google Forms response handling."

  alias Jido.Connect.Data
  alias Jido.Connect.Google.Forms.Client.Transport
  alias Jido.Connect.Google.Forms.Normalizer

  @doc "Normalizes the form response and reports Google Forms API errors."
  @spec handle_form_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_form_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    Normalizer.form(body)
  end

  def handle_form_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Forms form response was invalid", body)
  end

  def handle_form_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the batch update response and reports Google Forms API errors."
  @spec handle_batch_update_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    Normalizer.batch_update_result(body)
  end

  def handle_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Forms batch update response was invalid", body)
  end

  def handle_batch_update_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the response list response and reports Google Forms API errors."
  @spec handle_response_list_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_response_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, responses} <-
           normalize_items(
             body,
             "responses",
             &Normalizer.response/1,
             "Google Forms response list response was invalid"
           ) do
      {:ok,
       %{
         responses: responses,
         next_page_token: Data.get(body, "nextPageToken")
       }
       |> Data.compact()}
    end
  end

  def handle_response_list_response({:ok, %{status: _status, body: body}})
      when is_map(body) do
    Transport.invalid_success_response("Google Forms response list response was invalid", body)
  end

  def handle_response_list_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the response get response and reports Google Forms API errors."
  @spec handle_response_get_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_response_get_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    Normalizer.response(body)
  end

  def handle_response_get_response({:ok, %{status: _status, body: body}})
      when is_map(body) do
    Transport.invalid_success_response("Google Forms response get response was invalid", body)
  end

  def handle_response_get_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the watch response and reports Google Forms API errors."
  @spec handle_watch_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_watch_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    Normalizer.watch(body)
  end

  def handle_watch_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Forms watch response was invalid", body)
  end

  def handle_watch_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the watch delete response and reports Google Forms API errors."
  @spec handle_watch_delete_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_watch_delete_response({:ok, %{status: status}})
      when status in 200..299 do
    {:ok, %{deleted?: true}}
  end

  def handle_watch_delete_response({:ok, %{status: _status, body: body}})
      when is_map(body) do
    Transport.invalid_success_response(
      "Google Forms watch delete response was invalid",
      body
    )
  end

  def handle_watch_delete_response(response), do: Transport.handle_error_response(response)

  defp normalize_items(body, key, normalizer, message) do
    case Data.get(body, key, []) do
      items when is_list(items) ->
        normalize_list_items(items, normalizer, message, body)

      _invalid ->
        Transport.invalid_success_response(message, body)
    end
  end

  defp normalize_list_items(items, normalizer, message, body) do
    items
    |> Enum.reduce_while({:ok, []}, fn
      payload, {:ok, acc} when is_map(payload) ->
        case normalizer.(payload) do
          {:ok, item} -> {:cont, {:ok, [item | acc]}}
          {:error, _error} -> {:halt, Transport.invalid_success_response(message, body)}
        end

      _other, _acc ->
        {:halt, Transport.invalid_success_response(message, body)}
    end)
    |> case do
      {:ok, items} -> {:ok, Enum.reverse(items)}
      {:error, error} -> {:error, error}
    end
  end
end
