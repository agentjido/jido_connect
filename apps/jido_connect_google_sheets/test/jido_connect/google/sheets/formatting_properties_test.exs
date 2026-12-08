defmodule Jido.Connect.Google.Sheets.FormattingPropertiesTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Jido.Connect.Google.Sheets.{Formatting, Range}

  property "positive finite row intervals retain their exact bounds" do
    check all(
            first <- integer(1..100_000),
            height <- integer(0..1000),
            {column, start_column, end_column} <-
              member_of([{"A", 0, 1}, {"Z", 25, 26}, {"AA", 26, 27}, {"ZZ", 701, 702}])
          ) do
      last = first + height
      assert {:ok, parsed} = Range.parse_a1("'A!B'!#{column}#{first}:#{column}#{last}")
      assert parsed.sheet == "A!B"
      assert parsed.start_row == first - 1
      assert parsed.end_row == last
      assert parsed.start_column == start_column
      assert parsed.end_column == end_column
    end
  end

  property "equal shapes retain offsets and one extra row is rejected" do
    check all(
            source_row <- integer(1..1000),
            destination_row <- integer(1..1000),
            height <- integer(1..100),
            {last_column, width} <- member_of([{"A", 1}, {"Z", 26}, {"AA", 27}])
          ) do
      params = %{
        spreadsheet_id: "s1",
        source_range: "S!A#{source_row}:#{last_column}#{source_row + height - 1}",
        range: "'D !'!A#{destination_row}:#{last_column}#{destination_row + height - 1}"
      }

      assert {:ok, bounds} = Formatting.prepare(params)
      assert bounds.source.end_row - bounds.source.start_row == height
      assert bounds.destination.end_row - bounds.destination.start_row == height
      assert bounds.source.end_column - bounds.source.start_column == width
      assert bounds.destination.end_column - bounds.destination.start_column == width

      assert {:error, _} =
               Formatting.prepare(%{
                 params
                 | range: "D!A#{destination_row}:#{last_column}#{destination_row + height}"
               })
    end
  end

  property "copy requests preserve exact dimensions and agree for JSON keys" do
    check all(
            height <- integer(1..500),
            first <- integer(1..1000),
            source_id <- integer(0..100),
            destination_id <- integer(0..100)
          ) do
      params = %{
        spreadsheet_id: "s1",
        source_range: "S!AA#{first}:AC#{first + height - 1}",
        range: "D!A1:C#{height}"
      }

      metadata = %{
        spreadsheet_id: "s1",
        sheets: [
          %{title: "S", sheet_id: source_id, row_count: 1500, column_count: 29},
          %{title: "D", sheet_id: destination_id, row_count: 500, column_count: 3}
        ]
      }

      assert {:ok, prepared} = Formatting.prepare(params)
      assert {:ok, ^prepared} = Formatting.prepare(Jason.decode!(Jason.encode!(params)))
      assert {:ok, compiled} = Formatting.requests(prepared, metadata)
      assert [%{"copyPaste" => copy}] = compiled.requests
      assert copy["source"]["sheetId"] == source_id
      assert copy["destination"]["sheetId"] == destination_id
      assert copy["source"]["endRowIndex"] - copy["source"]["startRowIndex"] == height
      assert copy["destination"]["endRowIndex"] == height
      assert copy["source"]["startColumnIndex"] == 26
      assert copy["source"]["endColumnIndex"] == 29
      assert copy["destination"]["endColumnIndex"] == 3
      assert copy["pasteType"] == "PASTE_FORMAT"
      refute Jason.encode!(compiled) =~ "userEnteredValue"
      refute Jason.encode!(compiled) =~ "formula"
    end
  end

  property "explicit style subsets determine masks; JSON keys and repeated preparation agree" do
    check all(
            keys <-
              member_of([
                [:bold],
                [:italic],
                [:font_size],
                [:bold, :italic],
                [:bold, :font_size],
                [:italic, :font_size],
                [:bold, :italic, :font_size]
              ]),
            bold <- boolean(),
            italic <- boolean(),
            size <- integer(1..300)
          ) do
      format = Map.take(%{bold: bold, italic: italic, font_size: size}, keys)
      params = %{spreadsheet_id: "s1", range: "S!B4", format: format}

      metadata = %{
        spreadsheet_id: "s1",
        sheets: [%{title: "S", sheet_id: 0, row_count: 4, column_count: 2}]
      }

      assert {:ok, prepared} = Formatting.prepare(params)
      assert {:ok, ^prepared} = Formatting.prepare(Jason.decode!(Jason.encode!(params)))
      assert {:ok, ^prepared} = Formatting.prepare(params)
      assert {:ok, compiled} = Formatting.requests(prepared, metadata)
      assert {:ok, ^compiled} = Formatting.requests(prepared, metadata)
      [repeat] = compiled.requests
      masks = String.split(repeat["repeatCell"]["fields"], ",")
      paths = %{bold: "bold", italic: "italic", font_size: "fontSize"}

      assert Enum.sort(masks) ==
               Enum.sort(Enum.map(keys, &("userEnteredFormat.textFormat." <> paths[&1])))

      text = repeat["repeatCell"]["cell"]["userEnteredFormat"]["textFormat"]
      for key <- keys, do: assert(text[paths[key]] == format[key])
      assert Map.keys(compiled) |> Enum.sort() == [:applied_fields, :requests]
      refute Jason.encode!(compiled) =~ "userEnteredValue"
      refute Jason.encode!(compiled) =~ "formula"

      assert {:error, _} =
               Formatting.prepare(Map.put(params, :requests, [%{deleteSheet: %{sheetId: 0}}]))

      assert {:error, _} = Formatting.prepare(Map.put(params, :skip_permissions, true))
    end
  end
end
