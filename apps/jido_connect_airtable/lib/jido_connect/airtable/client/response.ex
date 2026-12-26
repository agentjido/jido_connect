defmodule Jido.Connect.Airtable.Client.Response do
  @moduledoc "Airtable response handling."

  alias Jido.Connect.Airtable.Client.Transport
  alias Jido.Connect.Airtable.Normalizer
  alias Jido.Connect.Data

  @doc "Handles a list bases response."
  @spec handle_list_bases_response(term()) ::
          {:ok, [Jido.Connect.Airtable.Base.t()]} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_list_bases_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_items(
      body,
      "bases",
      &Normalizer.base/1,
      "Airtable list bases response was invalid"
    )
  end

  def handle_list_bases_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable list bases response was invalid", body)
  end

  def handle_list_bases_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a get base schema response."
  @spec handle_get_base_response(term()) ::
          {:ok, Jido.Connect.Airtable.Base.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_get_base_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.base(body) do
      {:ok, base} ->
        {:ok, base}

      {:error, _error} ->
        Transport.invalid_success_response("Airtable base response was invalid", body)
    end
  end

  def handle_get_base_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable base response was invalid", body)
  end

  def handle_get_base_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a list tables response."
  @spec handle_list_tables_response(term()) ::
          {:ok,
           %{
             required(:tables) => [Jido.Connect.Airtable.Table.t()],
             optional(:offset) => String.t()
           }}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_list_tables_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, tables} <-
           normalize_items(
             body,
             "tables",
             &Normalizer.table/1,
             "Airtable list tables response was invalid"
           ) do
      result = %{
        tables: tables,
        offset: Data.get(body, "offset")
      }

      {:ok, Data.compact(result)}
    end
  end

  def handle_list_tables_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable list tables response was invalid", body)
  end

  def handle_list_tables_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a list records response."
  @spec handle_list_records_response(term()) ::
          {:ok,
           %{
             required(:records) => [Jido.Connect.Airtable.Record.t()],
             optional(:offset) => String.t()
           }}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_list_records_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, records} <-
           normalize_items(
             body,
             "records",
             &Normalizer.record/1,
             "Airtable list records response was invalid"
           ) do
      result = %{
        records: records,
        offset: Data.get(body, "offset")
      }

      {:ok, Data.compact(result)}
    end
  end

  def handle_list_records_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable list records response was invalid", body)
  end

  def handle_list_records_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a get record response."
  @spec handle_get_record_response(term()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_get_record_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.record(body) do
      {:ok, record} ->
        {:ok, record}

      {:error, _error} ->
        Transport.invalid_success_response("Airtable record response was invalid", body)
    end
  end

  def handle_get_record_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable record response was invalid", body)
  end

  def handle_get_record_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a create record response."
  @spec handle_create_record_response(term()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_create_record_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.record(body) do
      {:ok, record} ->
        {:ok, record}

      {:error, _error} ->
        Transport.invalid_success_response("Airtable create record response was invalid", body)
    end
  end

  def handle_create_record_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable create record response was invalid", body)
  end

  def handle_create_record_response(response), do: Transport.handle_error_response(response)

  @doc "Handles an update record response."
  @spec handle_update_record_response(term()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_update_record_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.record(body) do
      {:ok, record} ->
        {:ok, record}

      {:error, _error} ->
        Transport.invalid_success_response("Airtable update record response was invalid", body)
    end
  end

  def handle_update_record_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable update record response was invalid", body)
  end

  def handle_update_record_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a delete record response."
  @spec handle_delete_record_response(term()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_delete_record_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Normalizer.record(body) do
      {:ok, record} ->
        {:ok, record}

      {:error, _error} ->
        Transport.invalid_success_response("Airtable delete record response was invalid", body)
    end
  end

  def handle_delete_record_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable delete record response was invalid", body)
  end

  def handle_delete_record_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a batch create records response."
  @spec handle_create_records_response(term()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_create_records_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_items(
      body,
      "records",
      &Normalizer.record/1,
      "Airtable batch create records response was invalid"
    )
  end

  def handle_create_records_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable batch create records response was invalid", body)
  end

  def handle_create_records_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a batch update records response."
  @spec handle_update_records_response(term()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_update_records_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_items(
      body,
      "records",
      &Normalizer.record/1,
      "Airtable batch update records response was invalid"
    )
  end

  def handle_update_records_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable batch update records response was invalid", body)
  end

  def handle_update_records_response(response), do: Transport.handle_error_response(response)

  @doc "Handles a batch delete records response."
  @spec handle_delete_records_response(term()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def handle_delete_records_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_items(
      body,
      "records",
      &Normalizer.record/1,
      "Airtable batch delete records response was invalid"
    )
  end

  def handle_delete_records_response({:ok, %{status: _status, body: body}}) do
    Transport.invalid_success_response("Airtable batch delete records response was invalid", body)
  end

  def handle_delete_records_response(response), do: Transport.handle_error_response(response)

  defp normalize_items(body, key, normalizer, message) do
    case Data.get(body, key, []) do
      items when is_list(items) ->
        normalize_list(items, normalizer, message, body)

      _invalid ->
        Transport.invalid_success_response(message, body)
    end
  end

  defp normalize_list(items, normalizer, message, body) do
    items
    |> Enum.reduce_while({:ok, []}, fn payload, {:ok, acc} ->
      case normalizer.(payload) do
        {:ok, item} -> {:cont, {:ok, [item | acc]}}
        {:error, _error} -> {:halt, Transport.invalid_success_response(message, body)}
      end
    end)
    |> case do
      {:ok, items} -> {:ok, Enum.reverse(items)}
      {:error, error} -> {:error, error}
    end
  end
end
