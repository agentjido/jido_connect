defmodule Jido.Connect.Google.Sheets.ClientTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Google.Sheets.{Client, DeveloperMetadata, Spreadsheet, ValueRange}
  alias Jido.Connect.Google.Sheets.Handlers.Actions.FormatSheetRange

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(
      :jido_connect_google_sheets,
      :google_sheets_api_base_url,
      "https://sheets.test"
    )

    Application.put_env(:jido_connect_google, :google_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn ->
      Application.delete_env(:jido_connect_google_sheets, :google_sheets_api_base_url)
      Application.delete_env(:jido_connect_google, :google_req_options)
    end)
  end

  test "formatting handler reuses normalized metadata and one batch HTTP write" do
    owner = self()

    for mode <- [%{format: %{bold: false}}, %{source_range: "'Source !'!AA2"}] do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(owner, {:format_http, conn.method})

        case conn.method do
          "GET" ->
            assert conn.request_path == "/v4/spreadsheets/sheet123"
            assert conn.query_params["includeGridData"] == "false"
            refute Map.has_key?(conn.query_params, "ranges")

            Req.Test.json(conn, %{
              "spreadsheetId" => "sheet123",
              "sheets" => [
                %{"properties" => %{"sheetId" => 9, "title" => "Other"}},
                format_tab(0, "S", 4, 2),
                format_tab(7, "Source !", 2, 27)
              ]
            })

          "POST" ->
            assert conn.request_path == "/v4/spreadsheets/sheet123:batchUpdate"
            {:ok, body, conn} = Plug.Conn.read_body(conn)
            send(owner, {:format_payload, Jason.decode!(body)})
            Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "replies" => [%{}]})
        end
      end)

      input = Map.merge(%{spreadsheet_id: "sheet123", range: "S!B4"}, mode)

      assert {:ok, %{formatting: summary}} =
               FormatSheetRange.run(input, %{credentials: %{access_token: "token"}})

      assert summary.spreadsheet_id == "sheet123"
      assert summary.range == "S!B4"
      assert_received {:format_http, "GET"}
      assert_received {:format_http, "POST"}
      assert_received {:format_payload, %{"requests" => [request]} = payload}

      assert Map.delete(payload, "requests") == %{
               "includeSpreadsheetInResponse" => false,
               "responseRanges" => [],
               "responseIncludeGridData" => false
             }

      if Map.has_key?(mode, :format) do
        assert request == %{
                 "repeatCell" => %{
                   "range" => %{
                     "sheetId" => 0,
                     "startRowIndex" => 3,
                     "endRowIndex" => 4,
                     "startColumnIndex" => 1,
                     "endColumnIndex" => 2
                   },
                   "cell" => %{"userEnteredFormat" => %{"textFormat" => %{"bold" => false}}},
                   "fields" => "userEnteredFormat.textFormat.bold"
                 }
               }
      else
        assert request == %{
                 "copyPaste" => %{
                   "source" => %{
                     "sheetId" => 7,
                     "startRowIndex" => 1,
                     "endRowIndex" => 2,
                     "startColumnIndex" => 26,
                     "endColumnIndex" => 27
                   },
                   "destination" => %{
                     "sheetId" => 0,
                     "startRowIndex" => 3,
                     "endRowIndex" => 4,
                     "startColumnIndex" => 1,
                     "endColumnIndex" => 2
                   },
                   "pasteType" => "PASTE_FORMAT"
                 }
               }

        assert summary.source_range == "'Source !'!AA2"
      end

      refute_received {:format_http, _}
    end
  end

  test "invalid formatting ranges and dimensions never reach HTTP" do
    Req.Test.stub(__MODULE__, fn _ -> flunk("invalid formatting reached HTTP") end)

    for params <- [
          %{spreadsheet_id: "sheet123", range: "A1", format: %{bold: false}},
          %{spreadsheet_id: "sheet123", range: "S!A0", format: %{bold: false}},
          %{spreadsheet_id: "sheet123", range: "S!B2:A1", format: %{bold: false}},
          %{spreadsheet_id: "sheet123", range: "S!A:A", format: %{bold: false}},
          %{spreadsheet_id: "sheet123", range: "S!A2147483648", format: %{bold: false}},
          %{spreadsheet_id: "sheet123", range: "D!A1", source_range: "A1"},
          %{spreadsheet_id: "sheet123", range: "D!A1:B2", source_range: "S!A1:D1"},
          %{spreadsheet_id: "sheet123", range: "D!A1:B2", source_range: "S!A1:B3"}
        ] do
      assert {:error, _} =
               Jido.Connect.Google.Sheets.Handlers.Actions.FormatSheetRange.run(params, %{
                 credentials: %{access_token: "token"}
               })
    end
  end

  test "formatting checks both ranges against the read grid dimensions before writing" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "sheets" => [format_tab(0, "S", 4, 2), format_tab(1, "D", 8, 4)]
      })
    end)

    for input <- [
          %{range: "D!A9", format: %{bold: false}},
          %{range: "D!E1", source_range: "S!B4"},
          %{range: "D!D8", source_range: "S!C4"}
        ] do
      assert {:error, %Jido.Connect.Error.ValidationError{reason: :sheet_range_out_of_bounds}} =
               FormatSheetRange.run(Map.put(input, :spreadsheet_id, "sheet123"), %{
                 credentials: %{access_token: "token"}
               })
    end
  end

  test "formatting preserves HTTP failures and malformed success normalization" do
    for {failure_method, status, body} <- [
          {"GET", 403, %{"error" => %{"message" => "denied"}}},
          {"POST", 403, %{"error" => %{"message" => "denied"}}},
          {"GET", 200, "invalid"},
          {"POST", 200, "invalid"},
          {"POST", 200, %{}}
        ] do
      Req.Test.stub(__MODULE__, fn conn ->
        if conn.method == failure_method do
          conn |> Plug.Conn.put_status(status) |> Req.Test.json(body)
        else
          Req.Test.json(conn, %{
            "spreadsheetId" => "sheet123",
            "sheets" => [format_tab(0, "S", 4, 2)]
          })
        end
      end)

      assert {:error, _} =
               FormatSheetRange.run(
                 %{spreadsheet_id: "sheet123", range: "S!B4", format: %{bold: true}},
                 %{credentials: %{access_token: "token"}}
               )
    end
  end

  test "formatting requires one reply object for each submitted request" do
    for response <- [
          %{},
          %{"replies" => []},
          %{"replies" => [%{}]},
          %{"replies" => [%{}, "bad reply"]},
          %{"replies" => [%{}, %{}, %{}]},
          %{"replies" => [%{}, %{}]}
        ] do
      Req.Test.stub(__MODULE__, fn
        %{method: "GET"} = conn ->
          Req.Test.json(conn, %{
            "spreadsheetId" => "sheet123",
            "sheets" => [format_tab(0, "S", 4, 2)]
          })

        %{method: "POST"} = conn ->
          {:ok, body, conn} = Plug.Conn.read_body(conn)

          assert %{"requests" => [%{"repeatCell" => _}, %{"updateBorders" => _}]} =
                   Jason.decode!(body)

          Req.Test.json(conn, Map.put(response, "spreadsheetId", "sheet123"))
      end)

      result =
        FormatSheetRange.run(
          %{
            spreadsheet_id: "sheet123",
            range: "S!B4",
            format: %{bold: false, borders: %{top: %{style: "SOLID"}}}
          },
          %{credentials: %{access_token: "token"}}
        )

      if response == %{"replies" => [%{}, %{}]} do
        assert {:ok, %{formatting: %{applied_fields: ["bold", "borders"]}}} = result
      else
        assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} = result
      end
    end
  end

  defp format_tab(id, title, rows, columns) do
    %{
      "properties" => %{
        "sheetId" => id,
        "title" => title,
        "gridProperties" => %{"rowCount" => rows, "columnCount" => columns}
      }
    }
  end

  test "gets spreadsheet metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v4/spreadsheets/sheet123"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer token"]
      assert conn.query_params["ranges"] == "Sheet1!A1:B2"
      assert conn.query_params["includeGridData"] == "false"

      Req.Test.json(conn, spreadsheet_payload())
    end)

    assert {:ok, %Spreadsheet{} = spreadsheet} =
             Client.get_spreadsheet(
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"], include_grid_data: false},
               "token"
             )

    assert spreadsheet.spreadsheet_id == "sheet123"
    assert spreadsheet.title == "Budget"
  end

  test "creates spreadsheet" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "properties" => %{"title" => "Budget", "timeZone" => "America/Chicago"},
               "sheets" => [
                 %{
                   "properties" => %{
                     "title" => "Plan",
                     "gridProperties" => %{"rowCount" => 100, "columnCount" => 20}
                   }
                 }
               ]
             }

      Req.Test.json(conn, spreadsheet_payload())
    end)

    assert {:ok, %Spreadsheet{} = spreadsheet} =
             Client.create_spreadsheet(
               %{
                 title: "Budget",
                 time_zone: "America/Chicago",
                 sheet_title: "Plan",
                 row_count: 100,
                 column_count: 20
               },
               "token"
             )

    assert spreadsheet.spreadsheet_id == "sheet123"
  end

  test "gets values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values/Sheet1%21A1%3AB2"
      assert conn.query_params["majorDimension"] == "ROWS"

      Req.Test.json(conn, %{
        "range" => "Sheet1!A1:B2",
        "majorDimension" => "ROWS",
        "values" => [["Name", "Count"], ["A", 1]]
      })
    end)

    assert {:ok, %ValueRange{} = value_range} =
             Client.get_values(
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2", major_dimension: "ROWS"},
               "token"
             )

    assert value_range.range == "Sheet1!A1:B2"
    assert value_range.values == [["Name", "Count"], ["A", 1]]
  end

  test "batch gets values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchGet"
      assert conn.query_string =~ "ranges=Sheet1%21A1%3AB2"
      assert conn.query_string =~ "ranges=Sheet2%21A1%3AA1"
      assert conn.query_params["majorDimension"] == "ROWS"
      assert conn.query_params["valueRenderOption"] == "FORMATTED_VALUE"
      assert conn.query_params["dateTimeRenderOption"] == "FORMATTED_STRING"

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "valueRanges" => [
          %{"range" => "Sheet1!A1:B2", "majorDimension" => "ROWS", "values" => [["A"]]},
          %{"range" => "Sheet2!A1:A1", "majorDimension" => "ROWS", "values" => [["B"]]}
        ]
      })
    end)

    assert {:ok, result} =
             Client.batch_get_values(
               %{
                 spreadsheet_id: "sheet123",
                 ranges: ["Sheet1!A1:B2", "Sheet2!A1:A1"],
                 major_dimension: "ROWS",
                 value_render_option: "FORMATTED_VALUE",
                 date_time_render_option: "FORMATTED_STRING"
               },
               "token"
             )

    assert result.spreadsheet_id == "sheet123"

    assert [%ValueRange{range: "Sheet1!A1:B2"}, %ValueRange{range: "Sheet2!A1:A1"}] =
             result.value_ranges
  end

  test "gets spreadsheet by data filter" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123:getByDataFilter"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "dataFilters" => [%{"a1Range" => "Sheet1!A1:B2"}],
               "includeGridData" => false,
               "excludeTablesInBandedRanges" => false
             }

      Req.Test.json(conn, spreadsheet_payload())
    end)

    assert {:ok, %Spreadsheet{} = spreadsheet} =
             Client.get_spreadsheet_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{a1Range: "Sheet1!A1:B2"}],
                 include_grid_data: false,
                 exclude_tables_in_banded_ranges: false
               },
               "token"
             )

    assert spreadsheet.spreadsheet_id == "sheet123"
  end

  test "batch gets values by data filter" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchGetByDataFilter"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "dataFilters" => [%{"a1Range" => "Sheet1!A1:B2"}],
               "majorDimension" => "ROWS",
               "valueRenderOption" => "FORMATTED_VALUE"
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "valueRanges" => [
          %{
            "valueRange" => %{
              "range" => "Sheet1!A1:B2",
              "majorDimension" => "ROWS",
              "values" => [["A"]]
            },
            "dataFilters" => [%{"a1Range" => "Sheet1!A1:B2"}]
          }
        ]
      })
    end)

    assert {:ok, result} =
             Client.batch_get_values_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{a1Range: "Sheet1!A1:B2"}],
                 major_dimension: "ROWS",
                 value_render_option: "FORMATTED_VALUE"
               },
               "token"
             )

    assert result.spreadsheet_id == "sheet123"

    assert [%{value_range: %ValueRange{range: "Sheet1!A1:B2"}, data_filters: [_filter]}] =
             result.value_ranges
  end

  test "rejects malformed batch get response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "valueRanges" => "bad"})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_get_values(
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]},
               "token"
             )
  end

  test "rejects malformed batch get by data filter response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "valueRanges" => "bad"})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_get_values_by_data_filter(
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               "token"
             )
  end

  test "rejects malformed matched value range entries" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "valueRanges" => ["bad"]})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_get_values_by_data_filter(
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               "token"
             )
  end

  test "updates values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PUT"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values/Sheet1%21A1%3AB2"
      assert conn.query_params["valueInputOption"] == "USER_ENTERED"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "majorDimension" => "ROWS",
               "range" => "Sheet1!A1:B2",
               "values" => [["Name", "Count"], ["A", 1]]
             }

      Req.Test.json(conn, update_payload())
    end)

    assert {:ok, update} =
             Client.update_values(
               %{
                 spreadsheet_id: "sheet123",
                 range: "Sheet1!A1:B2",
                 values: [["Name", "Count"], ["A", 1]],
                 value_input_option: "USER_ENTERED"
               },
               "token"
             )

    assert update.updated_range == "Sheet1!A1:B2"
    assert update.updated_cells == 4
  end

  test "batch updates values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchUpdate"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "valueInputOption" => "USER_ENTERED",
               "data" => [
                 %{
                   "range" => "Sheet1!A1:B2",
                   "majorDimension" => "ROWS",
                   "values" => [["Name", "Count"]]
                 },
                 %{
                   "range" => "Sheet2!A1:A1",
                   "majorDimension" => "COLUMNS",
                   "values" => [["Total"]]
                 }
               ],
               "includeValuesInResponse" => true
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "totalUpdatedRows" => 2,
        "totalUpdatedColumns" => 3,
        "totalUpdatedCells" => 3,
        "responses" => [
          %{"updatedRange" => "Sheet1!A1:B2", "updatedRows" => 1, "updatedCells" => 2},
          %{"updatedRange" => "Sheet2!A1:A1", "updatedRows" => 1, "updatedCells" => 1}
        ]
      })
    end)

    assert {:ok, result} =
             Client.batch_update_values(
               %{
                 spreadsheet_id: "sheet123",
                 value_input_option: "USER_ENTERED",
                 include_values_in_response: true,
                 data: [
                   %{range: "Sheet1!A1:B2", values: [["Name", "Count"]]},
                   %{range: "Sheet2!A1:A1", major_dimension: "COLUMNS", values: [["Total"]]}
                 ]
               },
               "token"
             )

    assert result.total_updated_cells == 3
    assert Enum.map(result.responses, & &1.updated_range) == ["Sheet1!A1:B2", "Sheet2!A1:A1"]
  end

  test "batch updates values by data filter" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchUpdateByDataFilter"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "valueInputOption" => "USER_ENTERED",
               "data" => [
                 %{
                   "dataFilter" => %{"a1Range" => "Sheet1!A1:B2"},
                   "majorDimension" => "ROWS",
                   "values" => [["Name", "Count"]]
                 }
               ],
               "includeValuesInResponse" => true
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "totalUpdatedCells" => 2,
        "responses" => [
          %{
            "dataFilter" => %{"a1Range" => "Sheet1!A1:B2"},
            "updatedRange" => "Sheet1!A1:B2",
            "updatedRows" => 1,
            "updatedColumns" => 2,
            "updatedCells" => 2,
            "updatedData" => %{"range" => "Sheet1!A1:B2", "values" => [["Name", "Count"]]}
          }
        ]
      })
    end)

    assert {:ok, result} =
             Client.batch_update_values_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 value_input_option: "USER_ENTERED",
                 include_values_in_response: true,
                 data: [
                   %{
                     data_filter: %{a1_range: "Sheet1!A1:B2"},
                     values: [["Name", "Count"]]
                   }
                 ]
               },
               "token"
             )

    assert result.total_updated_cells == 2
    assert [%{updated_range: "Sheet1!A1:B2", updated_data: %ValueRange{}}] = result.responses
  end

  test "rejects malformed batch update values response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "responses" => "bad"})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_update_values(
               %{
                 spreadsheet_id: "sheet123",
                 data: [%{range: "Sheet1!A1:B2", values: [["Name"]]}]
               },
               "token"
             )
  end

  test "rejects malformed batch update by data filter response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "responses" => "bad"})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_update_values_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 data: [%{data_filter: %{a1Range: "Sheet1!A1:B2"}, values: [["Name"]]}]
               },
               "token"
             )
  end

  test "rejects malformed updated data in batch update by data filter response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "responses" => [%{"updatedData" => "bad"}]
      })
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_update_values_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 data: [%{data_filter: %{a1Range: "Sheet1!A1:B2"}, values: [["Name"]]}]
               },
               "token"
             )
  end

  test "appends values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values/Sheet1%21A1%3AB2:append"
      assert conn.query_params["valueInputOption"] == "RAW"
      assert conn.query_params["insertDataOption"] == "INSERT_ROWS"

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "tableRange" => "Sheet1!A1:B2",
        "updates" => %{
          "updatedRange" => "Sheet1!A3:B3",
          "updatedRows" => 1,
          "updatedColumns" => 2,
          "updatedCells" => 2
        }
      })
    end)

    assert {:ok, update} =
             Client.append_values(
               %{
                 spreadsheet_id: "sheet123",
                 range: "Sheet1!A1:B2",
                 values: [["B", 2]],
                 insert_data_option: "INSERT_ROWS"
               },
               "token"
             )

    assert update.table_range == "Sheet1!A1:B2"
    assert update.updated_range == "Sheet1!A3:B3"
  end

  test "clears values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values/Sheet1%21A1%3AB2:clear"

      {:ok, body, conn} = Plug.Conn.read_body(conn)
      assert Jason.decode!(body) == %{}

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "clearedRange" => "Sheet1!A1:B2"
      })
    end)

    assert {:ok, update} =
             Client.clear_values(%{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"}, "token")

    assert update.cleared_range == "Sheet1!A1:B2"
  end

  test "batch clears values" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchClear"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "ranges" => ["Sheet1!A1:B2", "Sheet2!A1:A1"]
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "clearedRanges" => ["Sheet1!A1:B2", "Sheet2!A1:A1"]
      })
    end)

    assert {:ok, result} =
             Client.batch_clear_values(
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2", "Sheet2!A1:A1"]},
               "token"
             )

    assert result.cleared_ranges == ["Sheet1!A1:B2", "Sheet2!A1:A1"]
  end

  test "batch clears values by data filter" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/values:batchClearByDataFilter"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "dataFilters" => [%{"developerMetadataLookup" => %{"metadataKey" => "sync_id"}}]
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "clearedRanges" => ["Sheet1!A1:B2"]
      })
    end)

    assert {:ok, result} =
             Client.batch_clear_values_by_data_filter(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developer_metadata_lookup: %{metadata_key: "sync_id"}}]
               },
               "token"
             )

    assert result.cleared_ranges == ["Sheet1!A1:B2"]
  end

  test "rejects malformed batch clear response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, ["bad"])
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.batch_clear_values(
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]},
               "token"
             )
  end

  test "gets developer metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v4/spreadsheets/sheet123/developerMetadata/123"

      Req.Test.json(conn, developer_metadata_payload())
    end)

    assert {:ok, %DeveloperMetadata{} = metadata} =
             Client.get_developer_metadata(
               %{spreadsheet_id: "sheet123", metadata_id: 123},
               "token"
             )

    assert metadata.metadata_id == 123
    assert metadata.metadata_key == "sync_id"
  end

  test "rejects malformed developer metadata response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, ["bad"])
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.get_developer_metadata(
               %{spreadsheet_id: "sheet123", metadata_id: 123},
               "token"
             )
  end

  test "searches developer metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123/developerMetadata:search"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "dataFilters" => [%{"developerMetadataLookup" => %{"metadataKey" => "sync_id"}}]
             }

      Req.Test.json(conn, %{
        "matchedDeveloperMetadata" => [
          %{
            "developerMetadata" => developer_metadata_payload(),
            "dataFilters" => [%{"developerMetadataLookup" => %{"metadataKey" => "sync_id"}}]
          }
        ]
      })
    end)

    assert {:ok, result} =
             Client.search_developer_metadata(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
               },
               "token"
             )

    assert [%{developer_metadata: %DeveloperMetadata{metadata_id: 123}}] =
             result.matched_developer_metadata
  end

  test "rejects malformed developer metadata search response" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"matchedDeveloperMetadata" => "bad"})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.search_developer_metadata(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
               },
               "token"
             )
  end

  test "rejects malformed matched developer metadata entries" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"matchedDeveloperMetadata" => ["bad"]})
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.search_developer_metadata(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
               },
               "token"
             )
  end

  test "rejects malformed developer metadata search body" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, ["bad"])
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{reason: :invalid_response}} =
             Client.search_developer_metadata(
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
               },
               "token"
             )
  end

  test "adds sheet" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123:batchUpdate"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert %{
               "requests" => [
                 %{
                   "addSheet" => %{
                     "properties" => %{
                       "title" => "Forecast",
                       "gridProperties" => %{"rowCount" => 100, "columnCount" => 10}
                     }
                   }
                 }
               ]
             } = Jason.decode!(body)

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "replies" => [
          %{
            "addSheet" => %{
              "properties" => %{
                "sheetId" => 123,
                "title" => "Forecast",
                "index" => 1,
                "gridProperties" => %{"rowCount" => 100, "columnCount" => 10}
              }
            }
          }
        ]
      })
    end)

    assert {:ok, sheet} =
             Client.add_sheet(
               %{spreadsheet_id: "sheet123", title: "Forecast", row_count: 100, column_count: 10},
               "token"
             )

    assert sheet.sheet_id == 123
    assert sheet.title == "Forecast"
  end

  test "deletes sheet" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123:batchUpdate"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "requests" => [%{"deleteSheet" => %{"sheetId" => 123}}]
             }

      Req.Test.json(conn, %{"spreadsheetId" => "sheet123", "replies" => [%{}]})
    end)

    assert {:ok, %{spreadsheet_id: "sheet123", sheet_id: 123}} =
             Client.delete_sheet(%{spreadsheet_id: "sheet123", sheet_id: 123}, "token")
  end

  test "renames sheet" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123:batchUpdate"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "requests" => [
                 %{
                   "updateSheetProperties" => %{
                     "properties" => %{"sheetId" => 123, "title" => "Renamed"},
                     "fields" => "title"
                   }
                 }
               ]
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "replies" => [
          %{
            "updateSheetProperties" => %{
              "properties" => %{"sheetId" => 123, "title" => "Renamed"}
            }
          }
        ]
      })
    end)

    assert {:ok, sheet} =
             Client.rename_sheet(
               %{spreadsheet_id: "sheet123", sheet_id: 123, title: "Renamed"},
               "token"
             )

    assert sheet.sheet_id == 123
    assert sheet.title == "Renamed"
  end

  test "runs batch update" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v4/spreadsheets/sheet123:batchUpdate"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "requests" => [
                 %{
                   "repeatCell" => %{
                     "range" => %{"sheetId" => 123},
                     "fields" => "userEnteredFormat.textFormat.bold"
                   }
                 }
               ],
               "includeSpreadsheetInResponse" => true,
               "responseRanges" => ["Sheet1!A1:B2"]
             }

      Req.Test.json(conn, %{
        "spreadsheetId" => "sheet123",
        "replies" => [%{}],
        "updatedSpreadsheet" => %{"spreadsheetId" => "sheet123"}
      })
    end)

    assert {:ok, result} =
             Client.batch_update(
               %{
                 spreadsheet_id: "sheet123",
                 requests: [
                   %{
                     repeatCell: %{
                       range: %{sheetId: 123},
                       fields: "userEnteredFormat.textFormat.bold"
                     }
                   }
                 ],
                 include_spreadsheet_in_response: true,
                 response_ranges: ["Sheet1!A1:B2"]
               },
               "token"
             )

    assert result.spreadsheet_id == "sheet123"
    assert result.replies == [%{}]
    assert result.updated_spreadsheet == %{"spreadsheetId" => "sheet123"}
  end

  defp spreadsheet_payload do
    %{
      "spreadsheetId" => "sheet123",
      "properties" => %{"title" => "Budget"},
      "sheets" => [
        %{
          "properties" => %{
            "sheetId" => 0,
            "title" => "Sheet1",
            "index" => 0
          }
        }
      ]
    }
  end

  defp update_payload do
    %{
      "spreadsheetId" => "sheet123",
      "updatedRange" => "Sheet1!A1:B2",
      "updatedRows" => 2,
      "updatedColumns" => 2,
      "updatedCells" => 4
    }
  end

  defp developer_metadata_payload do
    %{
      "metadataId" => 123,
      "metadataKey" => "sync_id",
      "metadataValue" => "abc",
      "visibility" => "DOCUMENT",
      "location" => %{"locationType" => "SPREADSHEET"}
    }
  end
end
