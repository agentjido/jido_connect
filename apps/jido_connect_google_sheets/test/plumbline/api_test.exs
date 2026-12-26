defmodule JidoConnectGoogleSheets.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Sheets.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
    @spec writer() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Sheets.Client.DeveloperMetadata do
    @function get_developer_metadata: 2
    @function search_developer_metadata: 2
  end

  public_api Jido.Connect.Google.Sheets.Client.Params do
    @function spreadsheet_get_params: 1
    @function values_append_params: 1
    @function values_batch_get_params: 1
    @function values_get_params: 1
    @function values_update_params: 1
  end

  public_api Jido.Connect.Google.Sheets.Client.Response do
    @function handle_add_sheet_response: 1
    @function handle_batch_clear_values_response: 1
    @function handle_batch_update_response: 1
    @function handle_batch_update_values_by_data_filter_response: 1
    @function handle_batch_update_values_response: 1
    @function handle_delete_sheet_response: 2
    @function handle_developer_metadata_response: 1
    @function handle_developer_metadata_search_response: 1
    @function handle_matched_value_ranges_response: 1
    @function handle_rename_sheet_response: 1
    @function handle_spreadsheet_response: 1
    @function handle_update_result_response: 1
    @function handle_value_range_response: 1
    @function handle_value_ranges_response: 1
  end

  public_api Jido.Connect.Google.Sheets.Client.Spreadsheets do
    @function add_sheet: 2
    @function batch_update: 2
    @function create_spreadsheet: 2
    @function delete_sheet: 2
    @function get_spreadsheet: 2
    @function get_spreadsheet_by_data_filter: 2
    @function rename_sheet: 2
  end

  public_api Jido.Connect.Google.Sheets.Client.Transport do
    @function base_url: 0
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @function request: 1
  end

  public_api Jido.Connect.Google.Sheets.Client.Values do
    @function append_values: 2
    @function batch_clear_values: 2
    @function batch_clear_values_by_data_filter: 2
    @function batch_get_values: 2
    @function batch_get_values_by_data_filter: 2
    @function batch_update_values: 2
    @function batch_update_values_by_data_filter: 2
    @function clear_values: 2
    @function get_values: 2
    @function update_values: 2
  end

  public_api Jido.Connect.Google.Sheets.Client do
    @function add_sheet: 2
    @function append_values: 2
    @function batch_clear_values: 2
    @function batch_clear_values_by_data_filter: 2
    @function batch_get_values: 2
    @function batch_get_values_by_data_filter: 2
    @function batch_update: 2
    @function batch_update_values: 2
    @function batch_update_values_by_data_filter: 2
    @function clear_values: 2
    @function create_spreadsheet: 2
    @function delete_sheet: 2
    @function get_developer_metadata: 2
    @function get_spreadsheet: 2
    @function get_spreadsheet_by_data_filter: 2
    @function get_values: 2
    @function rename_sheet: 2
    @function search_developer_metadata: 2
    @function update_values: 2
  end

  public_api Jido.Connect.Google.Sheets.DataFilter do
    @function to_google_filter: 1
    @function to_google_filters: 1
    @function to_google_value_range: 1
    @function valid_filter?: 1
    @function valid_filters?: 1
    @function valid_value_range?: 1
  end

  public_api Jido.Connect.Google.Sheets.DeveloperMetadata do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct location: :optional,
            metadata: :optional,
            metadata_id: :required,
            metadata_key: :required,
            metadata_value: :optional,
            visibility: :required
    @type t() :: %Jido.Connect.Google.Sheets.DeveloperMetadata{
            location: map(),
            metadata: map(),
            metadata_id: integer(),
            metadata_key: binary(),
            metadata_value: binary() | nil | nil,
            visibility: binary()
          }
  end

  public_api Jido.Connect.Google.Sheets.Normalizer do
    @spec developer_metadata(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Sheets.DeveloperMetadata.t()}
    @spec sheet(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Sheets.Sheet.t()}
    @spec spreadsheet(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Sheets.Spreadsheet.t()}
    @spec update_result(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Sheets.UpdateResult.t()}
    @spec value_range(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Sheets.ValueRange.t()}
  end

  public_api Jido.Connect.Google.Sheets.Range do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct a1: :required,
            end_column: :optional,
            end_row: :optional,
            metadata: :optional,
            sheet: :optional,
            spreadsheet_id: :optional,
            start_column: :optional,
            start_row: :optional
    @type t() :: %Jido.Connect.Google.Sheets.Range{
            a1: binary(),
            end_column: integer() | nil | nil,
            end_row: integer() | nil | nil,
            metadata: map(),
            sheet: binary() | nil | nil,
            spreadsheet_id: binary() | nil | nil,
            start_column: integer() | nil | nil,
            start_row: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Sheets.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Google.Sheets.Sheet do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct column_count: :optional,
            hidden?: :optional,
            index: :optional,
            metadata: :optional,
            row_count: :optional,
            sheet_id: :required,
            title: :required,
            type: :optional
    @type t() :: %Jido.Connect.Google.Sheets.Sheet{
            column_count: integer() | nil | nil,
            hidden?: boolean(),
            index: integer() | nil | nil,
            metadata: map(),
            row_count: integer() | nil | nil,
            sheet_id: integer(),
            title: binary(),
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Sheets.Spreadsheet do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct locale: :optional,
            metadata: :optional,
            sheets: :optional,
            spreadsheet_id: :required,
            spreadsheet_url: :optional,
            time_zone: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Google.Sheets.Spreadsheet{
            locale: binary() | nil | nil,
            metadata: map(),
            sheets: [
              %Jido.Connect.Google.Sheets.Sheet{
                column_count: integer() | nil | nil,
                hidden?: boolean(),
                index: integer() | nil | nil,
                metadata: map(),
                row_count: integer() | nil | nil,
                sheet_id: integer(),
                title: binary(),
                type: binary() | nil | nil
              }
            ],
            spreadsheet_id: binary(),
            spreadsheet_url: binary() | nil | nil,
            time_zone: binary() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Sheets.UpdateResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct cleared_range: :optional,
            metadata: :optional,
            spreadsheet_id: :optional,
            table_range: :optional,
            updated_cells: :optional,
            updated_columns: :optional,
            updated_range: :optional,
            updated_rows: :optional
    @type t() :: %Jido.Connect.Google.Sheets.UpdateResult{
            cleared_range: binary() | nil | nil,
            metadata: map(),
            spreadsheet_id: binary() | nil | nil,
            table_range: binary() | nil | nil,
            updated_cells: integer(),
            updated_columns: integer(),
            updated_range: binary() | nil | nil,
            updated_rows: integer()
          }
  end

  public_api Jido.Connect.Google.Sheets.ValueRange do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct major_dimension: :optional,
            metadata: :optional,
            range: :required,
            spreadsheet_id: :optional,
            values: :optional
    @type t() :: %Jido.Connect.Google.Sheets.ValueRange{
            major_dimension: binary(),
            metadata: map(),
            range: binary(),
            spreadsheet_id: binary() | nil | nil,
            values: [[any()]]
          }
  end

  public_api Jido.Connect.Google.Sheets do
    @function destructive_pack: 0
    @function readonly_pack: 0
    @function writer_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
