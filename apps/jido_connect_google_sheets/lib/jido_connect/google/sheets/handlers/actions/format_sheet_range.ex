defmodule Jido.Connect.Google.Sheets.Handlers.Actions.FormatSheetRange do
  @moduledoc false

  alias Jido.Connect.Data
  alias Jido.Connect.Google.Sheets.{Client, Formatting}
  alias Jido.Connect.Google.Sheets.Client.Transport

  def run(input, %{credentials: credentials}) do
    access_token = Map.get(credentials, :access_token)

    with {:ok, prepared} <- Formatting.prepare(input),
         {:ok, client} <- fetch_client(credentials),
         {:ok, metadata} <-
           client.get_spreadsheet(
             %{
               spreadsheet_id: prepared.spreadsheet_id,
               ranges: [],
               include_grid_data: false
             },
             access_token
           ),
         {:ok, request} <- Formatting.requests(prepared, metadata),
         {:ok, result} <-
           client.batch_update(
             %{
               spreadsheet_id: prepared.spreadsheet_id,
               requests: request.requests,
               include_spreadsheet_in_response: false,
               response_ranges: [],
               response_include_grid_data: false
             },
             access_token
           ),
         :ok <- validate_result(result, prepared.spreadsheet_id, length(request.requests)) do
      summary = %{
        spreadsheet_id: prepared.spreadsheet_id,
        range: prepared.destination.a1,
        applied_fields: request.applied_fields
      }

      summary =
        if prepared.source, do: Map.put(summary, :source_range, prepared.source.a1), else: summary

      {:ok, %{formatting: summary}}
    end
  end

  defp fetch_client(%{google_sheets_client: client}) when is_atom(client), do: {:ok, client}
  defp fetch_client(_credentials), do: {:ok, Client}

  defp validate_result(result, spreadsheet_id, request_count) when is_map(result) do
    replies = Data.get(result, :replies)

    if Data.get(result, :spreadsheet_id) == spreadsheet_id and is_list(replies) and
         length(replies) == request_count and Enum.all?(replies, &is_map/1),
       do: :ok,
       else: invalid_result(result)
  end

  defp validate_result(result, _spreadsheet_id, _request_count), do: invalid_result(result)

  defp invalid_result(result),
    do:
      Transport.invalid_success_response("Google Sheets formatting response was invalid", result)
end
