defmodule Jido.Connect.Airtable.Client.Records do
  @moduledoc false

  alias Jido.Connect.Airtable.Client.{Response, Transport}
  alias Jido.Connect.Http

  @doc "Lists records from an Airtable table."
  @spec list_records(map(), String.t()) ::
          {:ok,
           %{
             required(:records) => [Jido.Connect.Airtable.Record.t()],
             optional(:offset) => String.t()
           }}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def list_records(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)

    query_params =
      params
      |> Map.take([:offset, :page_size, :max_records, :view, :fields, :filter_by_formula, :sort])
      |> maybe_put_sort()
      |> maybe_put_filter()
      |> record_query()

    Transport.api_request(access_token)
    |> Req.merge(url: Http.url_with_query("/v0/#{base_id}/#{table_id}", query_params))
    |> Req.get()
    |> Response.handle_list_records_response()
  end

  @doc "Gets a single record from an Airtable table."
  @spec get_record(map(), String.t()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def get_record(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    record_id = Map.fetch!(params, :record_id)

    Transport.api_request(access_token)
    |> Req.merge(url: "/v0/#{base_id}/#{table_id}/#{record_id}")
    |> Req.get()
    |> Response.handle_get_record_response()
  end

  @doc "Creates a new record in an Airtable table."
  @spec create_record(map(), String.t()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def create_record(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    fields = Map.fetch!(params, :fields)
    typecast = Map.get(params, :typecast, false)

    Transport.api_request(access_token)
    |> Req.merge(
      url: "/v0/#{base_id}/#{table_id}",
      json: %{fields: fields, typecast: typecast}
    )
    |> Req.post()
    |> Response.handle_create_record_response()
  end

  @doc "Updates an existing record in an Airtable table."
  @spec update_record(map(), String.t()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def update_record(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    record_id = Map.fetch!(params, :record_id)
    fields = Map.fetch!(params, :fields)
    typecast = Map.get(params, :typecast, false)

    Transport.api_request(access_token)
    |> Req.merge(
      url: "/v0/#{base_id}/#{table_id}/#{record_id}",
      json: %{fields: fields, typecast: typecast}
    )
    |> Req.patch()
    |> Response.handle_update_record_response()
  end

  @doc "Deletes a record from an Airtable table."
  @spec delete_record(map(), String.t()) ::
          {:ok, Jido.Connect.Airtable.Record.t()} | {:error, Jido.Connect.Error.ProviderError.t()}
  def delete_record(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    record_id = Map.fetch!(params, :record_id)

    Transport.api_request(access_token)
    |> Req.merge(url: "/v0/#{base_id}/#{table_id}/#{record_id}")
    |> Req.delete()
    |> Response.handle_delete_record_response()
  end

  defp record_query(params) do
    {fields, options} = Map.pop(params, :fields)
    Map.to_list(options) ++ Enum.map(List.wrap(fields), &{"fields[]", &1})
  end

  defp maybe_put_sort(%{sort: sort} = params) when is_list(sort) do
    sort_json = Jason.encode!(sort)
    params |> Map.delete(:sort) |> Map.put(:sort, sort_json)
  end

  defp maybe_put_sort(params), do: params

  defp maybe_put_filter(%{filter_by_formula: filter} = params) when is_binary(filter) do
    params |> Map.delete(:filter_by_formula) |> Map.put(:filterByFormula, filter)
  end

  defp maybe_put_filter(params), do: params

  # ---------------------------------------------------------------------------
  # Batch operations
  # ---------------------------------------------------------------------------

  @max_batch_size 10

  @doc "Creates up to #{@max_batch_size} records in a single request."
  @spec create_records(map(), String.t()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def create_records(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    records = Map.fetch!(params, :records)
    typecast = Map.get(params, :typecast, false)

    payload = Enum.map(records, fn fields -> %{fields: fields} end)

    Transport.api_request(access_token)
    |> Req.merge(
      url: "/v0/#{base_id}/#{table_id}",
      json: %{records: payload, typecast: typecast}
    )
    |> Req.post()
    |> Response.handle_create_records_response()
  end

  @doc "Updates up to #{@max_batch_size} records in a single request."
  @spec update_records(map(), String.t()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def update_records(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    records = Map.fetch!(params, :records)
    typecast = Map.get(params, :typecast, false)

    payload =
      Enum.map(records, fn record ->
        %{id: Map.fetch!(record, :id), fields: Map.fetch!(record, :fields)}
      end)

    Transport.api_request(access_token)
    |> Req.merge(
      url: "/v0/#{base_id}/#{table_id}",
      json: %{records: payload, typecast: typecast}
    )
    |> Req.patch()
    |> Response.handle_update_records_response()
  end

  @doc "Deletes up to #{@max_batch_size} records in a single request."
  @spec delete_records(map(), String.t()) ::
          {:ok, [Jido.Connect.Airtable.Record.t()]}
          | {:error, Jido.Connect.Error.ProviderError.t()}
  def delete_records(params, access_token) do
    base_id = Map.fetch!(params, :base_id)
    table_id = Map.fetch!(params, :table_id)
    record_ids = Map.fetch!(params, :record_ids)

    query_params = Enum.map(record_ids, &{"records[]", &1})

    Transport.api_request(access_token)
    |> Req.merge(url: Http.url_with_query("/v0/#{base_id}/#{table_id}", query_params))
    |> Req.delete()
    |> Response.handle_delete_records_response()
  end
end
