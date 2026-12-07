# Jido Connect Google Sheets

`jido_connect_google_sheets` is the Google Sheets provider package for
`jido_connect`.

It depends on `jido_connect_google` for shared Google auth, transport, scope,
pagination, and account helpers.

## Installation

```elixir
def deps do
  [
    {:jido_connect, "~> 0.8"},
    {:jido_connect_google, "~> 0.8"},
    {:jido_connect_google_sheets, "~> 0.8"}
  ]
end
```

For Git dependencies during local integration testing:

```elixir
def deps do
  [
    {:jido_connect_google_sheets,
     github: "agentjido/jido_connect",
     sparse: "apps/jido_connect_google_sheets"}
  ]
end
```

## OAuth Scopes

The provider declares the shared Google identity scopes plus Sheets product
scopes:

- `openid`
- `email`
- `profile`
- `https://www.googleapis.com/auth/spreadsheets.readonly`
- `https://www.googleapis.com/auth/spreadsheets`

Basic read actions accept either the read-only Sheets scope or the full Sheets
scope. Google Sheets data-filter and developer metadata endpoints require
`https://www.googleapis.com/auth/spreadsheets`, even when the action is
read-only. Write actions also require `https://www.googleapis.com/auth/spreadsheets`.

## Tool Surface

Implemented actions:

- `google.sheets.spreadsheet.get`
- `google.sheets.spreadsheet.create`
- `google.sheets.spreadsheet.get_by_data_filter`
- `google.sheets.values.get`
- `google.sheets.values.batch_get`
- `google.sheets.values.batch_get_by_data_filter`
- `google.sheets.values.update`
- `google.sheets.values.append`
- `google.sheets.values.clear`
- `google.sheets.values.batch_update`
- `google.sheets.values.batch_update_by_data_filter`
- `google.sheets.values.batch_clear`
- `google.sheets.values.batch_clear_by_data_filter`
- `google.sheets.developer_metadata.get`
- `google.sheets.developer_metadata.search`
- `google.sheets.sheet.add`
- `google.sheets.sheet.delete`
- `google.sheets.sheet.rename`
- `google.sheets.range.format`
- `google.sheets.batch_update`

## Cell Formatting

`google.sheets.range.format` (`format_sheet_range` in generated Actions) applies
explicit styles or copies formatting within one spreadsheet. It requires the full
Sheets write scope and declares confirmation `:required_for_ai`.

Provide a finite, sheet-qualified destination `range` and exactly one of:

- `format`: a nonempty object with colors (`#RRGGBB`), bold/italic, font size/family,
  alignment, wrapping, number format, or named border edges. For example,
  `%{spreadsheet_id: "s1", range: "Sheet1!B4", format: %{background_color: "#FFFF00", bold: false}}`.
- `source_range`: an equally sized finite range in the same spreadsheet. For example,
  `%{spreadsheet_id: "s1", range: "'sheet 1 copied'!A1:G1", source_range: "Sheet1!A1:G1"}`.

`Sheets.Formatting.format_schema/0` is the authoritative nested Zoi style schema.
Baseline-compatible Spark fields describe `format` as a map; the handler enforces
its nested constraints before provider access. Hosts can reuse the richer Zoi schema.
`Formatting.prepare/1` retains each parsed range, and `Formatting.requests/2` resolves
exact tab IDs from normalized metadata. A successful operation makes one metadata
read without grid data and one batch write through the existing client.

Explicit masks preserve omitted styles and meaningful `false` values. Border `NONE`
clears only its named edge. Copying uses `PASTE_FORMAT`, which excludes data validation
and column widths. Values and formulas remain unchanged. Copying uses the source's
current formatting, without a snapshot or an undo guarantee. Cross-spreadsheet copy,
sheet duplication, source-style inspection and structural mutations are excluded.

Success is `%{formatting: %{spreadsheet_id: id, range: destination, applied_fields: fields}}`;
copy results also include `source_range`. No cell content or update count is invented.
Provider errors remain errors. See the
[Google copy-format sample](https://developers.google.com/workspace/sheets/api/samples/data#copy_paste_cell_formatting).

## Catalog Search And Describe

```elixir
alias Jido.Connect.Catalog
alias Jido.Connect.Google.Sheets

Catalog.search_tools("sheet values",
  modules: [Sheets],
  packs: Sheets.catalog_packs(),
  pack: :google_sheets_readonly
)

{:ok, descriptor} =
  Catalog.describe_tool("google.sheets.values.get",
    modules: [Sheets],
    packs: Sheets.catalog_packs(),
    pack: :google_sheets_readonly
  )

descriptor.tool.id
#=> "google.sheets.values.get"
```

## Tool Availability

Generated plugin availability covers every Sheets action. Hosts can pass a
durable connection plus optional allow lists to see `:available`,
`:missing_scopes`, `:connection_required`, or `:disabled_by_policy` per tool:

```elixir
Jido.Connect.Google.Sheets.Plugin.tool_availability(%{
  connection: connection,
  allowed_actions: ["google.sheets.values.get"]
})
```

## Calling A Tool

Hosts own connection lookup, credential leasing, persistence, and policy. Pass
the runtime `context` and short-lived `credential_lease` into catalog calls:

```elixir
alias Jido.Connect.Catalog
alias Jido.Connect.Google.Sheets

{:ok, result} =
  Catalog.call_tool(
    "google.sheets.values.update",
    %{
      spreadsheet_id: "1abc...",
      range: "Sheet1!A1:B2",
      values: [["Name", "Count"], ["A", 1]],
      value_input_option: "USER_ENTERED"
    },
    modules: [Sheets],
    packs: Sheets.catalog_packs(),
    pack: :google_sheets_writer,
    context: context,
    credential_lease: credential_lease
  )

result.update.updated_cells
```

## Built-In Packs

`Sheets.catalog_packs/0` returns two storage-free catalog packs:

- `:google_sheets_readonly` exposes spreadsheet metadata reads and single or
  batch value reads that work with `spreadsheets.readonly`.
- `:google_sheets_writer` exposes read tools, spreadsheet creation, value
  writes, value batch writes/clears, provider-specific data-filter tools,
  developer metadata tools, sheet add/delete/rename, and bounded range formatting. It intentionally
  excludes raw `google.sheets.batch_update`.

Data-filter inputs use Google Sheets DataFilter shape inside this provider
package, for example `%{a1Range: "Sheet1!A1:B2"}` or
`%{developerMetadataLookup: %{metadataKey: "sync_id"}}`. Snake-case aliases such
as `%{a1_range: "Sheet1!A1:B2"}` are normalized to Google's JSON field names.

Use the raw batch update action outside the writer pack when a host explicitly
wants to expose the full Google Sheets batchUpdate escape hatch.
