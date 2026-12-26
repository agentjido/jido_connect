defmodule Jido.Connect.Google.Sheets.BatchValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Sheets.Client.Params
  alias Jido.Connect.Google.Sheets.Client.Response
  alias Jido.Connect.Google.Sheets.Handlers.Actions

  test "rejects malformed or oversized batches before dispatch" do
    ctx = %{credentials: %{}}

    for data <- [nil, [], List.duplicate(%{}, 101), [42], [%{}], [%{range: "A1", values: 42}]] do
      assert {:error, %{reason: reason}} = Actions.BatchUpdateValues.run(%{data: data}, ctx)
      assert reason in [:invalid_batch_update_values_data, :invalid_batch_update_values_entry]

      assert {:error, %{reason: reason}} =
               Actions.BatchUpdateValuesByDataFilter.run(%{data: data}, ctx)

      assert reason in [
               :invalid_batch_update_by_data_filter_data,
               :invalid_batch_update_by_data_filter_entry
             ]
    end
  end

  test "rejects malformed collections in successful batch responses" do
    for entries <- ["invalid", [42]] do
      response = {:ok, %{status: 200, body: %{"valueRanges" => entries, "responses" => entries}}}
      assert {:error, _} = Response.handle_value_ranges_response(response)
      assert {:error, _} = Response.handle_matched_value_ranges_response(response)
      assert {:error, _} = Response.handle_batch_update_values_response(response)
      assert {:error, _} = Response.handle_batch_update_values_by_data_filter_response(response)
    end
  end

  test "rejects invalid range lists and data filters" do
    ctx = %{credentials: %{}}

    for values <- [nil, [], [" "], [42]] do
      assert {:error, _} = Actions.BatchClearValues.run(%{ranges: values}, ctx)
      assert {:error, _} = Actions.BatchGetValues.run(%{ranges: values}, ctx)
      assert {:error, _} = Actions.BatchGetValuesByDataFilter.run(%{data_filters: values}, ctx)
    end
  end

  def batch_clear_values(input, "token"), do: {:ok, input.ranges}
  def batch_get_values_by_data_filter(input, "token"), do: {:ok, %{filters: input.data_filters}}

  test "forwards valid ranges and filters" do
    ctx = %{credentials: %{google_sheets_client: __MODULE__, access_token: "token"}}
    filters = [%{a1_range: "A1"}]
    assert {:ok, %{batch_clear: ["A1"]}} = Actions.BatchClearValues.run(%{ranges: ["A1"]}, ctx)

    assert {:ok, %{filters: ^filters}} =
             Actions.BatchGetValuesByDataFilter.run(%{data_filters: filters}, ctx)
  end

  def batch_update_values(input, "token"),
    do: {:ok, %{responses: input.data, option: input.value_input_option}}

  def batch_update_values_by_data_filter(input, "token"),
    do: {:ok, %{responses: input.data, option: input.value_input_option}}

  test "applies batch defaults and retains explicit input options" do
    ctx = %{credentials: %{google_sheets_client: __MODULE__, access_token: "token"}}
    entry = %{range: "A1", values: [[1]]}

    assert {:ok, %{batch_update: %{responses: [%{major_dimension: "ROWS"}], option: "RAW"}}} =
             Actions.BatchUpdateValues.run(%{data: [entry]}, ctx)

    filtered = %{data_filter: %{a1_range: "A1"}, values: [[2]]}

    assert {:ok, %{batch_update: %{option: "USER_ENTERED"}}} =
             Actions.BatchUpdateValuesByDataFilter.run(
               %{data: [filtered], value_input_option: "USER_ENTERED"},
               ctx
             )
  end

  test "rejects absent reply properties and malformed metadata matches" do
    response =
      {:ok, %{status: 200, body: %{"replies" => [], "matchedDeveloperMetadata" => "invalid"}}}

    assert {:error, _} = Response.handle_add_sheet_response(response)
    assert {:error, _} = Response.handle_rename_sheet_response(response)
    assert {:error, _} = Response.handle_developer_metadata_search_response(response)
  end

  test "omits absent range and rendering options and preserves repeated ranges" do
    assert Params.spreadsheet_get_params(%{ranges: nil}) == []
    assert Params.spreadsheet_get_params(%{}) == []
    assert Params.values_batch_get_params(%{ranges: "A1", major_dimension: ""}) == [ranges: "A1"]
    assert Params.values_batch_get_params(%{ranges: ["A1", "B2"]}) == [ranges: "A1", ranges: "B2"]
  end
end
