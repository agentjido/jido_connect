defmodule Jido.Connect.Google.SheetsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.Google.TestSupport.ConnectorContracts
  alias Jido.Connect.Google.Sheets

  @sheets_action_modules [
    Jido.Connect.Google.Sheets.Actions.GetSpreadsheet,
    Jido.Connect.Google.Sheets.Actions.GetValues,
    Jido.Connect.Google.Sheets.Actions.BatchGetValues,
    Jido.Connect.Google.Sheets.Actions.UpdateValues,
    Jido.Connect.Google.Sheets.Actions.AppendValues,
    Jido.Connect.Google.Sheets.Actions.ClearValues,
    Jido.Connect.Google.Sheets.Actions.BatchUpdateValues,
    Jido.Connect.Google.Sheets.Actions.BatchClearValues,
    Jido.Connect.Google.Sheets.Actions.CreateSpreadsheet,
    Jido.Connect.Google.Sheets.Actions.AddSheet,
    Jido.Connect.Google.Sheets.Actions.DeleteSheet,
    Jido.Connect.Google.Sheets.Actions.RenameSheet,
    Jido.Connect.Google.Sheets.Actions.FormatSheetRange,
    Jido.Connect.Google.Sheets.Actions.BatchUpdate,
    Jido.Connect.Google.Sheets.Actions.GetSpreadsheetByDataFilter,
    Jido.Connect.Google.Sheets.Actions.BatchGetValuesByDataFilter,
    Jido.Connect.Google.Sheets.Actions.BatchUpdateValuesByDataFilter,
    Jido.Connect.Google.Sheets.Actions.BatchClearValuesByDataFilter,
    Jido.Connect.Google.Sheets.Actions.GetDeveloperMetadata,
    Jido.Connect.Google.Sheets.Actions.SearchDeveloperMetadata
  ]

  @sheets_dsl_fragments [
    Jido.Connect.Google.Sheets.Actions.Read,
    Jido.Connect.Google.Sheets.Actions.Write,
    Jido.Connect.Google.Sheets.Actions.ManageSpreadsheets,
    Jido.Connect.Google.Sheets.Actions.ManageSheets,
    Jido.Connect.Google.Sheets.Actions.DataFilters,
    Jido.Connect.Google.Sheets.Actions.DeveloperMetadata
  ]

  defmodule FakeSheetsClient do
    def get_spreadsheet(
          %{spreadsheet_id: "sheet123", ranges: [], include_grid_data: false},
          "token"
        ) do
      {:ok,
       Sheets.Spreadsheet.new!(%{
         spreadsheet_id: "sheet123",
         title: "Budget",
         sheets: [
           %{
             sheet_id: 0,
             title: "Sheet1"
           }
         ]
       })}
    end

    def get_values(%{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"}, "token") do
      {:ok,
       Sheets.ValueRange.new!(%{
         range: "Sheet1!A1:B2",
         values: [["Name", "Count"], ["A", 1]]
       })}
    end

    def batch_get_values(%{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]}, "token") do
      {:ok,
       %{
         spreadsheet_id: "sheet123",
         value_ranges: [
           Sheets.ValueRange.new!(%{
             range: "Sheet1!A1:B2",
             values: [["Name", "Count"]]
           })
         ]
       }}
    end

    def get_spreadsheet_by_data_filter(
          %{
            spreadsheet_id: "sheet123",
            data_filters: [%{a1Range: "Sheet1!A1:B2"}],
            include_grid_data: false,
            exclude_tables_in_banded_ranges: false
          },
          "token"
        ) do
      {:ok,
       Sheets.Spreadsheet.new!(%{
         spreadsheet_id: "sheet123",
         title: "Budget",
         sheets: [%{sheet_id: 0, title: "Sheet1"}]
       })}
    end

    def batch_get_values_by_data_filter(
          %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
          "token"
        ) do
      {:ok,
       %{
         spreadsheet_id: "sheet123",
         value_ranges: [
           %{
             value_range:
               Sheets.ValueRange.new!(%{
                 range: "Sheet1!A1:B2",
                 values: [["Name", "Count"]]
               }),
             data_filters: [%{a1Range: "Sheet1!A1:B2"}]
           }
         ]
       }}
    end

    def create_spreadsheet(%{title: "Budget"}, "token") do
      {:ok,
       Sheets.Spreadsheet.new!(%{
         spreadsheet_id: "sheet123",
         title: "Budget",
         sheets: [%{sheet_id: 0, title: "Sheet1"}]
       })}
    end

    def update_values(
          %{
            spreadsheet_id: "sheet123",
            range: "Sheet1!A1:B2",
            values: [["Name", "Count"]],
            major_dimension: "ROWS",
            value_input_option: "RAW",
            include_values_in_response: false
          },
          "token"
        ) do
      {:ok,
       Sheets.UpdateResult.new!(%{
         spreadsheet_id: "sheet123",
         updated_range: "Sheet1!A1:B2",
         updated_rows: 1,
         updated_columns: 2,
         updated_cells: 2
       })}
    end

    def append_values(
          %{
            spreadsheet_id: "sheet123",
            range: "Sheet1!A1:B2",
            values: [["A", 1]],
            major_dimension: "ROWS",
            value_input_option: "RAW",
            include_values_in_response: false
          },
          "token"
        ) do
      {:ok,
       Sheets.UpdateResult.new!(%{
         spreadsheet_id: "sheet123",
         table_range: "Sheet1!A1:B2",
         updated_range: "Sheet1!A3:B3",
         updated_rows: 1,
         updated_columns: 2,
         updated_cells: 2
       })}
    end

    def clear_values(%{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"}, "token") do
      {:ok,
       Sheets.UpdateResult.new!(%{
         spreadsheet_id: "sheet123",
         cleared_range: "Sheet1!A1:B2"
       })}
    end

    def batch_update_values(
          %{
            spreadsheet_id: "sheet123",
            value_input_option: "RAW",
            include_values_in_response: false,
            data: [
              %{
                range: "Sheet1!A1:B2",
                values: [["Name", "Count"]],
                major_dimension: "ROWS"
              }
            ]
          },
          "token"
        ) do
      {:ok,
       %{
         spreadsheet_id: "sheet123",
         total_updated_cells: 2,
         responses: [
           Sheets.UpdateResult.new!(%{
             updated_range: "Sheet1!A1:B2",
             updated_cells: 2
           })
         ]
       }}
    end

    def batch_update_values_by_data_filter(
          %{
            spreadsheet_id: "sheet123",
            value_input_option: "RAW",
            include_values_in_response: false,
            data: [
              %{
                data_filter: %{a1Range: "Sheet1!A1:B2"},
                values: [["Name", "Count"]]
              }
            ]
          },
          "token"
        ) do
      {:ok,
       %{
         spreadsheet_id: "sheet123",
         total_updated_cells: 2,
         responses: [
           %{
             updated_range: "Sheet1!A1:B2",
             updated_cells: 2,
             data_filter: %{a1Range: "Sheet1!A1:B2"}
           }
         ]
       }}
    end

    def batch_clear_values(%{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]}, "token") do
      {:ok, %{spreadsheet_id: "sheet123", cleared_ranges: ["Sheet1!A1:B2"]}}
    end

    def batch_clear_values_by_data_filter(
          %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
          "token"
        ) do
      {:ok, %{spreadsheet_id: "sheet123", cleared_ranges: ["Sheet1!A1:B2"]}}
    end

    def add_sheet(%{spreadsheet_id: "sheet123", title: "Forecast"}, "token") do
      {:ok,
       Sheets.Sheet.new!(%{
         sheet_id: 123,
         title: "Forecast",
         index: 1
       })}
    end

    def delete_sheet(%{spreadsheet_id: "sheet123", sheet_id: 123}, "token") do
      {:ok, %{spreadsheet_id: "sheet123", sheet_id: 123}}
    end

    def rename_sheet(%{spreadsheet_id: "sheet123", sheet_id: 123, title: "Renamed"}, "token") do
      {:ok,
       Sheets.Sheet.new!(%{
         sheet_id: 123,
         title: "Renamed"
       })}
    end

    def batch_update(
          %{
            spreadsheet_id: "sheet123",
            requests: [%{repeatCell: %{fields: "userEnteredFormat.textFormat.bold"}}],
            include_spreadsheet_in_response: false,
            response_ranges: [],
            response_include_grid_data: false
          },
          "token"
        ) do
      {:ok, %{spreadsheet_id: "sheet123", replies: [%{}]}}
    end

    def get_developer_metadata(%{spreadsheet_id: "sheet123", metadata_id: 123}, "token") do
      {:ok,
       Sheets.DeveloperMetadata.new!(%{
         metadata_id: 123,
         metadata_key: "sync_id",
         metadata_value: "abc",
         visibility: "DOCUMENT"
       })}
    end

    def search_developer_metadata(
          %{
            spreadsheet_id: "sheet123",
            data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
          },
          "token"
        ) do
      {:ok,
       %{
         matched_developer_metadata: [
           %{
             developer_metadata:
               Sheets.DeveloperMetadata.new!(%{
                 metadata_id: 123,
                 metadata_key: "sync_id",
                 metadata_value: "abc",
                 visibility: "DOCUMENT"
               }),
             data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
           }
         ]
       }}
    end
  end

  test "declares Google Sheets provider metadata" do
    spec = Sheets.integration()

    assert spec.id == :google_sheets
    assert spec.package == :jido_connect_google_sheets
    assert spec.name == "Google Sheets"
    assert spec.tags == [:google, :workspace, :spreadsheets, :productivity]

    ConnectorContracts.assert_google_naming_and_catalog_conventions(Sheets,
      id_prefix: "google.sheets.",
      pack_id_prefix: "google_sheets_",
      module_namespace: Jido.Connect.Google.Sheets
    )

    assert [%{id: :user, kind: :oauth2, refresh?: true, pkce?: true} = profile] =
             spec.auth_profiles

    assert "openid" in profile.default_scopes
    assert "https://www.googleapis.com/auth/spreadsheets.readonly" in profile.optional_scopes

    assert Enum.map(spec.actions, & &1.id) == [
             "google.sheets.spreadsheet.get",
             "google.sheets.values.get",
             "google.sheets.values.batch_get",
             "google.sheets.values.update",
             "google.sheets.values.append",
             "google.sheets.values.clear",
             "google.sheets.values.batch_update",
             "google.sheets.values.batch_clear",
             "google.sheets.spreadsheet.create",
             "google.sheets.sheet.add",
             "google.sheets.sheet.delete",
             "google.sheets.sheet.rename",
             "google.sheets.range.format",
             "google.sheets.batch_update",
             "google.sheets.spreadsheet.get_by_data_filter",
             "google.sheets.values.batch_get_by_data_filter",
             "google.sheets.values.batch_update_by_data_filter",
             "google.sheets.values.batch_clear_by_data_filter",
             "google.sheets.developer_metadata.get",
             "google.sheets.developer_metadata.search"
           ]
  end

  test "compiles generated Jido modules for actions and plugin" do
    ConnectorContracts.assert_generated_surface(Sheets,
      otp_app: :jido_connect_google_sheets,
      action_modules: @sheets_action_modules,
      plugin_module: Jido.Connect.Google.Sheets.Plugin,
      plugin_name: "google_sheets"
    )

    ConnectorContracts.assert_catalog_pack_delegates(Sheets,
      readonly_pack: :google_sheets_readonly,
      writer_pack: :google_sheets_writer
    )

    ConnectorContracts.assert_plugin_tool_availability(Sheets)
  end

  test "loads Sheets Spark DSL fragments" do
    ConnectorContracts.assert_spark_fragments(@sheets_dsl_fragments)
  end

  test "resolves Sheets scopes for read/write operation shapes" do
    resolver = Jido.Connect.Google.Sheets.ScopeResolver

    ConnectorContracts.assert_scope_resolver_shape(resolver, [
      "https://www.googleapis.com/auth/spreadsheets.readonly"
    ])

    assert resolver.required_scopes(
             %{id: "google.sheets.values.update"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/spreadsheets.readonly"]}
           ) == ["https://www.googleapis.com/auth/spreadsheets"]

    assert resolver.required_scopes(
             %{id: "google.sheets.values.batch_update"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/spreadsheets.readonly"]}
           ) == ["https://www.googleapis.com/auth/spreadsheets"]

    assert resolver.required_scopes(
             %{id: "google.sheets.values.batch_get_by_data_filter"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/spreadsheets.readonly"]}
           ) == ["https://www.googleapis.com/auth/spreadsheets"]

    assert resolver.required_scopes(
             %{action_id: "google.sheets.values.get"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/spreadsheets"]}
           ) == ["https://www.googleapis.com/auth/spreadsheets"]

    assert resolver.required_scopes(%{}, %{}, %{}) == [
             "https://www.googleapis.com/auth/spreadsheets.readonly"
           ]
  end

  test "invokes get spreadsheet through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              spreadsheet: %{
                spreadsheet_id: "sheet123",
                title: "Budget",
                sheets: [%{sheet_id: 0, title: "Sheet1"}]
              }
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.spreadsheet.get",
               %{spreadsheet_id: "sheet123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes get values through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              value_range: %{
                range: "Sheet1!A1:B2",
                values: [["Name", "Count"], ["A", 1]]
              }
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.get",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch get values through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              spreadsheet_id: "sheet123",
              value_ranges: [%{range: "Sheet1!A1:B2", values: [["Name", "Count"]]}]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_get",
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes get spreadsheet by data filter through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{spreadsheet: %{spreadsheet_id: "sheet123", title: "Budget"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.spreadsheet.get_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch get by data filter through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              spreadsheet_id: "sheet123",
              value_ranges: [
                %{
                  value_range: %{range: "Sheet1!A1:B2", values: [["Name", "Count"]]},
                  data_filters: [%{a1Range: "Sheet1!A1:B2"}]
                }
              ]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_get_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               context: context,
               credential_lease: lease
             )
  end

  test "read actions accept full Sheets write scope" do
    {context, lease} =
      context_and_lease(
        scopes: [
          "openid",
          "email",
          "profile",
          "https://www.googleapis.com/auth/spreadsheets"
        ]
      )

    assert {:ok, %{value_range: %{range: "Sheet1!A1:B2"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.get",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes update values through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              update: %{
                spreadsheet_id: "sheet123",
                updated_range: "Sheet1!A1:B2",
                updated_cells: 2
              }
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.update",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2", values: [["Name", "Count"]]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes create spreadsheet through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{spreadsheet: %{spreadsheet_id: "sheet123", title: "Budget"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.spreadsheet.create",
               %{title: "Budget"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes append values through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{update: %{table_range: "Sheet1!A1:B2", updated_range: "Sheet1!A3:B3"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.append",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2", values: [["A", 1]]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes clear values through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{update: %{cleared_range: "Sheet1!A1:B2"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.clear",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch update values through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              batch_update: %{
                spreadsheet_id: "sheet123",
                total_updated_cells: 2,
                responses: [%{updated_range: "Sheet1!A1:B2"}]
              }
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_update",
               %{
                 spreadsheet_id: "sheet123",
                 data: [%{range: "Sheet1!A1:B2", values: [["Name", "Count"]]}]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch clear values through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{batch_clear: %{cleared_ranges: ["Sheet1!A1:B2"]}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_clear",
               %{spreadsheet_id: "sheet123", ranges: ["Sheet1!A1:B2"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch update values by data filter through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              batch_update: %{
                spreadsheet_id: "sheet123",
                total_updated_cells: 2,
                responses: [%{updated_range: "Sheet1!A1:B2"}]
              }
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_update_by_data_filter",
               %{
                 spreadsheet_id: "sheet123",
                 data: [%{data_filter: %{a1Range: "Sheet1!A1:B2"}, values: [["Name", "Count"]]}]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch clear values by data filter through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{batch_clear: %{cleared_ranges: ["Sheet1!A1:B2"]}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_clear_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes developer metadata actions through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{developer_metadata: %{metadata_id: 123, metadata_key: "sync_id"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.developer_metadata.get",
               %{spreadsheet_id: "sheet123", metadata_id: 123},
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              matched_developer_metadata: [
                %{developer_metadata: %{metadata_id: 123, metadata_key: "sync_id"}}
              ]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.developer_metadata.search",
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{developerMetadataLookup: %{metadataKey: "sync_id"}}]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes add sheet through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{sheet: %{sheet_id: 123, title: "Forecast"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.sheet.add",
               %{spreadsheet_id: "sheet123", title: "Forecast"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes delete sheet through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{result: %{spreadsheet_id: "sheet123", sheet_id: 123}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.sheet.delete",
               %{spreadsheet_id: "sheet123", sheet_id: 123},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes rename sheet through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{sheet: %{sheet_id: 123, title: "Renamed"}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.sheet.rename",
               %{spreadsheet_id: "sheet123", sheet_id: 123, title: "Renamed"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes batch update through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{batch_update: %{spreadsheet_id: "sheet123", replies: [%{}]}}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.batch_update",
               %{
                 spreadsheet_id: "sheet123",
                 requests: [%{repeatCell: %{fields: "userEnteredFormat.textFormat.bold"}}]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "batch update validates request shape before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_update_request,
              details: %{index: 0}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.batch_update",
               %{spreadsheet_id: "sheet123", requests: [%{repeatCell: %{}, deleteSheet: %{}}]},
               context: context,
               credential_lease: lease
             )
  end

  test "batch value update validates range data before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_update_values_entry,
              details: %{index: 0}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_update",
               %{spreadsheet_id: "sheet123", data: [%{range: "", values: [["Name"]]}]},
               context: context,
               credential_lease: lease
             )
  end

  test "batch get validates ranges before client execution" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_get_values_ranges,
              details: %{expected: "non-empty list"}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_get",
               %{spreadsheet_id: "sheet123", ranges: []},
               context: context,
               credential_lease: lease
             )
  end

  test "batch clear validates ranges before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_clear_values_ranges,
              details: %{expected: "non-empty A1 range strings"}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_clear",
               %{spreadsheet_id: "sheet123", ranges: [""]},
               context: context,
               credential_lease: lease
             )
  end

  test "data-filter actions validate provider data filters before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_data_filters,
              details: %{expected: "non-empty list with exactly one DataFilter selector per map"}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_get_by_data_filter",
               %{
                 spreadsheet_id: "sheet123",
                 data_filters: [%{a1Range: "Sheet1!A1:B2", gridRange: %{sheetId: 0}}]
               },
               context: context,
               credential_lease: lease
             )

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_data_filters}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.spreadsheet.get_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: []},
               context: context,
               credential_lease: lease
             )

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_data_filters}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_clear_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: [%{}]},
               context: context,
               credential_lease: lease
             )

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_data_filters}} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.developer_metadata.search",
               %{spreadsheet_id: "sheet123", data_filters: [%{gridRange: %{}}]},
               context: context,
               credential_lease: lease
             )
  end

  test "batch update by data filter validates data entries before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_update_by_data_filter_entry,
              details: %{index: 0}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_update_by_data_filter",
               %{spreadsheet_id: "sheet123", data: [%{data_filter: %{a1Range: ""}, values: []}]},
               context: context,
               credential_lease: lease
             )
  end

  test "batch value update validates non-empty data before client execution" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_batch_update_values_data,
              details: %{expected: "non-empty list"}
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_update",
               %{spreadsheet_id: "sheet123", data: []},
               context: context,
               credential_lease: lease
             )
  end

  test "fails before handler execution when required Sheets scopes are missing" do
    {context, lease} = context_and_lease(scopes: ["openid", "email", "profile"])

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/spreadsheets.readonly"]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.spreadsheet.get",
               %{spreadsheet_id: "sheet123"},
               context: context,
               credential_lease: lease
             )
  end

  test "write actions require full Sheets scope" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/spreadsheets"]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.update",
               %{spreadsheet_id: "sheet123", range: "Sheet1!A1:B2", values: [["Name", "Count"]]},
               context: context,
               credential_lease: lease
             )
  end

  test "data-filter reads require full Sheets scope" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/spreadsheets"]
            }} =
             Connect.invoke(
               Sheets.integration(),
               "google.sheets.values.batch_get_by_data_filter",
               %{spreadsheet_id: "sheet123", data_filters: [%{a1Range: "Sheet1!A1:B2"}]},
               context: context,
               credential_lease: lease
             )
  end

  defmodule FormattingClient do
    def get_spreadsheet(%{spreadsheet_id: id, ranges: [], include_grid_data: false}, "token") do
      send(self(), {:format_read, id})

      case id do
        "read-error" ->
          {:error, Connect.Error.validation("metadata denied", reason: :metadata_denied)}

        "missing-tab" ->
          {:ok, %{spreadsheet_id: id, sheets: []}}

        _ ->
          {:ok,
           Sheets.Spreadsheet.new!(%{
             spreadsheet_id: id,
             sheets: [
               %{sheet_id: 0, title: "S", row_count: 30, column_count: 10},
               %{sheet_id: 9, title: "D", row_count: 30, column_count: 10}
             ]
           })}
      end
    end

    def batch_update(%{spreadsheet_id: id, requests: requests} = params, "token") do
      send(self(), {:format_write, params})

      case id do
        "write-error" -> {:error, Connect.Error.validation("write denied", reason: :write_denied)}
        "bad-success" -> {:ok, nil}
        _ -> {:ok, %{spreadsheet_id: id, replies: Enum.map(requests, fn _ -> %{} end)}}
      end
    end
  end

  test "formatting invokes one metadata read and one bounded explicit or copy write" do
    {context, lease} = formatting_context_and_lease()

    for mode <- [%{format: %{bold: false}}, %{source_range: "S!A1"}] do
      input = Map.merge(%{spreadsheet_id: "sheet123", range: "D!B4"}, mode)

      assert {:ok, %{formatting: summary}} =
               Connect.invoke(Sheets, "google.sheets.range.format", input,
                 context: context,
                 credential_lease: lease
               )

      assert summary.spreadsheet_id == "sheet123"
      assert summary.range == "D!B4"
      assert_received {:format_read, "sheet123"}
      assert_received {:format_write, %{spreadsheet_id: "sheet123", requests: [request]} = write}

      assert Map.drop(write, [:requests, :spreadsheet_id]) == %{
               include_spreadsheet_in_response: false,
               response_ranges: [],
               response_include_grid_data: false
             }

      if Map.has_key?(mode, :format) do
        assert request["repeatCell"]["fields"] == "userEnteredFormat.textFormat.bold"

        assert request["repeatCell"]["cell"] == %{
                 "userEnteredFormat" => %{"textFormat" => %{"bold" => false}}
               }

        assert summary.applied_fields == ["bold"]
        refute Map.has_key?(summary, :source_range)
      else
        assert Map.keys(request) == ["copyPaste"]
        assert request["copyPaste"]["source"]["sheetId"] == 0
        assert request["copyPaste"]["destination"]["sheetId"] == 9
        assert request["copyPaste"]["pasteType"] == "PASTE_FORMAT"
        assert summary.applied_fields == ["format"]
        assert summary.source_range == "S!A1"
      end

      refute_received {:format_read, _}
      refute_received {:format_write, _}
    end
  end

  test "formatting copies within the same zero-ID tab using the existing runtime" do
    {context, lease} = formatting_context_and_lease()

    assert {:ok, %{formatting: %{range: "S!C4:D4", source_range: "S!A1:B1"}}} =
             Connect.invoke(
               Sheets,
               "google.sheets.range.format",
               %{spreadsheet_id: "sheet123", range: "S!C4:D4", source_range: "S!A1:B1"},
               context: context,
               credential_lease: lease
             )

    assert_received {:format_read, "sheet123"}
    assert_received {:format_write, %{requests: [%{"copyPaste" => copy}]}}
    assert copy["source"]["sheetId"] == 0
    assert copy["destination"]["sheetId"] == 0
    assert copy["pasteType"] == "PASTE_FORMAT"
    refute_received {:format_read, _}
    refute_received {:format_write, _}
  end

  test "formatting rejects an unavailable connection before provider execution" do
    {context, lease} = formatting_context_and_lease()
    context = %{context | connection: %{context.connection | status: :revoked}}

    assert {:error, _} =
             Connect.invoke(
               Sheets,
               "google.sheets.range.format",
               %{spreadsheet_id: "sheet123", range: "S!B4", format: %{bold: false}},
               context: context,
               credential_lease: lease
             )

    refute_received {:format_read, _}
    refute_received {:format_write, _}
  end

  test "formatting validation and scopes reject before client execution" do
    {context, lease} = formatting_context_and_lease()

    for input <- [
          %{spreadsheet_id: "sheet123", range: "D!A1"},
          %{spreadsheet_id: "sheet123", range: "D!A1", format: %{bold: nil}},
          %{
            spreadsheet_id: "sheet123",
            range: "D!A1",
            format: %{bold: false},
            source_range: "S!A1"
          },
          %{spreadsheet_id: "sheet123", range: "D!A1", source_range: "S!A1:B1"},
          %{spreadsheet_id: "sheet123", range: "A1", format: %{bold: true}}
        ] do
      assert {:error, _} =
               Connect.invoke(Sheets, "google.sheets.range.format", input,
                 context: context,
                 credential_lease: lease
               )
    end

    {readonly_context, readonly_lease} = context_and_lease()

    readonly_lease = %{
      readonly_lease
      | fields: Map.put(readonly_lease.fields, :google_sheets_client, FormattingClient)
    }

    assert {:error, %Connect.Error.AuthError{reason: :missing_scopes}} =
             Connect.invoke(
               Sheets,
               "google.sheets.range.format",
               %{spreadsheet_id: "sheet123", range: "D!A1", format: %{bold: true}},
               context: readonly_context,
               credential_lease: readonly_lease
             )

    refute_received {:format_read, _}
    refute_received {:format_write, _}
  end

  test "formatting preserves provider failures and rejects malformed success" do
    {context, lease} = formatting_context_and_lease()

    for {id, writes} <- [
          {"read-error", false},
          {"missing-tab", false},
          {"write-error", true},
          {"bad-success", true}
        ] do
      assert {:error, _} =
               Connect.invoke(
                 Sheets,
                 "google.sheets.range.format",
                 %{spreadsheet_id: id, range: "S!A1", format: %{bold: true}},
                 context: context,
                 credential_lease: lease
               )

      assert_received {:format_read, ^id}

      if writes,
        do: assert_received({:format_write, _}),
        else: refute_received({:format_write, _})
    end
  end

  test "formatting descriptor and generated Action retain the bounded write contract" do
    assert {:ok, descriptor} =
             Connect.Catalog.describe_tool("google.sheets.range.format", modules: [Sheets])

    assert descriptor.tool.id == "google.sheets.range.format"
    assert descriptor.risk == :write
    assert descriptor.confirmation == :required_for_ai
    schema = descriptor.input_json_schema |> Jason.encode!() |> Jason.decode!()
    assert schema["properties"]["format"]["type"] == "object"
    assert get_in(schema, ["properties", "format", "properties", "bold", "type"]) == "boolean"
    assert schema["properties"]["source_range"]["type"] == "string"
    assert descriptor.tool.description =~ "exactly one"
    assert Sheets.Actions.FormatSheetRange.operation_id() == "google.sheets.range.format"

    {context, lease} = formatting_context_and_lease()

    tool = Sheets.Actions.FormatSheetRange.to_tool()
    strict_schema = tool.parameters_schema |> Jason.encode!() |> Jason.decode!()
    format_schema = strict_schema["properties"]["format"]
    assert format_schema["additionalProperties"] == false
    assert format_schema["properties"]["bold"]["type"] == "boolean"

    assert "SOLID" in get_in(format_schema, [
             "properties",
             "borders",
             "properties",
             "top",
             "properties",
             "style",
             "enum"
           ])

    assert {:ok, result} =
             tool.function.(
               %{
                 "spreadsheet_id" => "sheet123",
                 "range" => "S!B4",
                 "format" => %{"bold" => false}
               },
               %{integration_context: context, credential_lease: lease}
             )

    assert %{"formatting" => %{"applied_fields" => ["bold"]}} = Jason.decode!(result)
  end

  test "writer pack exposes formatting while readonly and raw batch remain restricted" do
    assert {:ok, _} =
             Connect.Catalog.describe_tool("google.sheets.range.format",
               modules: [Sheets],
               packs: Sheets.catalog_packs(),
               pack: :google_sheets_writer
             )

    assert {:error, %Connect.Error.ValidationError{reason: :tool_not_in_pack}} =
             Connect.Catalog.describe_tool("google.sheets.range.format",
               modules: [Sheets],
               packs: Sheets.catalog_packs(),
               pack: :google_sheets_readonly
             )

    assert {:error, %Connect.Error.ValidationError{reason: :tool_not_in_pack}} =
             Connect.Catalog.describe_tool("google.sheets.batch_update",
               modules: [Sheets],
               packs: Sheets.catalog_packs(),
               pack: :google_sheets_writer
             )
  end

  defp formatting_context_and_lease do
    {context, lease} = context_and_lease(scopes: write_scopes())
    {context, %{lease | fields: Map.put(lease.fields, :google_sheets_client, FormattingClient)}}
  end

  defp write_scopes do
    [
      "openid",
      "email",
      "profile",
      "https://www.googleapis.com/auth/spreadsheets"
    ]
  end

  defp context_and_lease(opts \\ []) do
    scopes =
      Keyword.get(opts, :scopes, [
        "openid",
        "email",
        "profile",
        "https://www.googleapis.com/auth/spreadsheets.readonly"
      ])

    connection =
      Connect.Connection.new!(%{
        id: "conn_1",
        provider: :google,
        profile: :user,
        tenant_id: "tenant_1",
        owner_type: :app_user,
        owner_id: "user_1",
        status: :connected,
        scopes: scopes
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.new!(%{
        connection_id: "conn_1",
        provider: :google,
        profile: :user,
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        fields: %{access_token: "token", google_sheets_client: FakeSheetsClient},
        scopes: scopes
      })

    {context, lease}
  end
end
