defmodule Jido.Connect.Google.Sheets.CatalogPacks do
  @moduledoc "Curated catalog packs for common Google Sheets tool surfaces."

  alias Jido.Connect.Catalog.Pack

  @readonly_tools [
    "google.sheets.spreadsheet.get",
    "google.sheets.values.get",
    "google.sheets.values.batch_get"
  ]

  @full_scope_read_tools [
    "google.sheets.spreadsheet.get_by_data_filter",
    "google.sheets.values.batch_get_by_data_filter",
    "google.sheets.developer_metadata.get",
    "google.sheets.developer_metadata.search"
  ]

  @writer_tools @readonly_tools ++
                  @full_scope_read_tools ++
                  [
                    "google.sheets.spreadsheet.create",
                    "google.sheets.values.update",
                    "google.sheets.values.append",
                    "google.sheets.values.batch_update",
                    "google.sheets.values.batch_update_by_data_filter",
                    "google.sheets.sheet.add",
                    "google.sheets.sheet.rename"
                  ]

  @destructive_tools @writer_tools ++
                       [
                         "google.sheets.values.clear",
                         "google.sheets.values.batch_clear",
                         "google.sheets.values.batch_clear_by_data_filter",
                         "google.sheets.sheet.delete"
                       ]

  @doc "Returns all built-in Google Sheets catalog packs."
  @spec all() :: [Pack.t()]
  def all, do: [readonly(), writer(), destructive()]

  @doc "Read-only spreadsheet metadata and values pack."
  @spec readonly() :: Pack.t()
  def readonly do
    Pack.new!(%{
      id: :google_sheets_readonly,
      label: "Google Sheets read-only",
      description: "Read spreadsheet metadata and cell values without mutation tools.",
      filters: %{provider: :google_sheets},
      allowed_tools: @readonly_tools,
      metadata: %{package: :jido_connect_google_sheets, risk: :read}
    })
  end

  @doc "Common Google Sheets writer pack, excluding raw batchUpdate."
  @spec writer() :: Pack.t()
  def writer do
    Pack.new!(%{
      id: :google_sheets_writer,
      label: "Google Sheets writer",
      description: "Read and safely mutate Sheets values and tabs. Excludes raw batchUpdate.",
      filters: %{provider: :google_sheets},
      allowed_tools: @writer_tools,
      metadata: %{
        package: :jido_connect_google_sheets,
        risk: :write,
        excludes: [
          "google.sheets.batch_update",
          "google.sheets.values.clear",
          "google.sheets.values.batch_clear",
          "google.sheets.values.batch_clear_by_data_filter",
          "google.sheets.sheet.delete"
        ]
      }
    })
  end

  @doc "Google Sheets destructive pack for value clearing and sheet deletion."
  @spec destructive() :: Pack.t()
  def destructive do
    Pack.new!(%{
      id: :google_sheets_destructive,
      label: "Google Sheets destructive",
      description: "Read and write Sheets data, clear values, and delete sheets.",
      filters: %{provider: :google_sheets},
      allowed_tools: @destructive_tools,
      metadata: %{
        package: :jido_connect_google_sheets,
        risk: :destructive,
        excludes: ["google.sheets.batch_update"]
      }
    })
  end
end
