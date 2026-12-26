defmodule Jido.Connect.Google.Sheets.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Sheets.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_spreadsheet_response,
        :handle_value_range_response,
        :handle_value_ranges_response,
        :handle_matched_value_ranges_response,
        :handle_update_result_response,
        :handle_batch_update_values_response,
        :handle_batch_update_values_by_data_filter_response,
        :handle_batch_clear_values_response,
        :handle_developer_metadata_response,
        :handle_developer_metadata_search_response,
        :handle_add_sheet_response,
        :handle_rename_sheet_response,
        :handle_batch_update_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: :malformed}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end
end
