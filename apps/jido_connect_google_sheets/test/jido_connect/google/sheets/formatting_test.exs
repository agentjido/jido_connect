defmodule Jido.Connect.Google.Sheets.FormattingTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ValidationError
  alias Jido.Connect.Google.Sheets.{Formatting, Spreadsheet}

  @params %{spreadsheet_id: "s1", range: "'Destination !'!B4", format: %{bold: false}}

  test "every explicit property produces precise masks and retains false and black" do
    format = %{
      background_color: "#FF0000",
      text_color: "#000000",
      bold: false,
      italic: false,
      font_size: 12,
      font_family: "Arial",
      horizontal_alignment: "CENTER",
      vertical_alignment: "MIDDLE",
      wrap_strategy: "WRAP",
      number_format: %{type: "NUMBER", pattern: "0.00"},
      borders: %{top: %{style: "NONE"}, inner_horizontal: %{style: "DASHED", color: "#00FF00"}}
    }

    assert {:ok, prepared} = Formatting.prepare(%{@params | format: format})

    assert {:ok,
            %{
              requests: [%{"repeatCell" => repeat}, %{"updateBorders" => borders}],
              applied_fields: fields
            }} = Formatting.requests(prepared, metadata())

    cell = repeat["cell"]["userEnteredFormat"]

    assert cell["textFormat"] == %{
             "bold" => false,
             "italic" => false,
             "fontSize" => 12,
             "fontFamily" => "Arial",
             "foregroundColorStyle" => %{
               "rgbColor" => %{"red" => 0.0, "green" => 0.0, "blue" => 0.0}
             }
           }

    assert cell["backgroundColorStyle"] == %{
             "rgbColor" => %{"red" => 1.0, "green" => 0.0, "blue" => 0.0}
           }

    assert cell["horizontalAlignment"] == "CENTER"
    assert cell["verticalAlignment"] == "MIDDLE"
    assert cell["wrapStrategy"] == "WRAP"
    assert cell["numberFormat"] == %{"type" => "NUMBER", "pattern" => "0.00"}

    assert String.split(repeat["fields"], ",") ==
             Enum.sort([
               "userEnteredFormat.backgroundColorStyle",
               "userEnteredFormat.textFormat.foregroundColorStyle",
               "userEnteredFormat.textFormat.bold",
               "userEnteredFormat.textFormat.italic",
               "userEnteredFormat.textFormat.fontSize",
               "userEnteredFormat.textFormat.fontFamily",
               "userEnteredFormat.horizontalAlignment",
               "userEnteredFormat.verticalAlignment",
               "userEnteredFormat.wrapStrategy",
               "userEnteredFormat.numberFormat.type",
               "userEnteredFormat.numberFormat.pattern"
             ])

    assert repeat["range"] == grid(0, 3, 4, 1, 2)
    assert Map.keys(borders) |> Enum.sort() == ["innerHorizontal", "range", "top"]
    assert borders["top"] == %{"style" => "NONE"}

    assert borders["innerHorizontal"] == %{
             "style" => "DASHED",
             "colorStyle" => %{"rgbColor" => %{"red" => 0.0, "green" => 1.0, "blue" => 0.0}}
           }

    assert fields == format |> Map.keys() |> Enum.map(&to_string/1) |> Enum.sort()
  end

  test "border-only and number-type-only requests leave unmentioned properties out" do
    assert {:ok, prepared} =
             Formatting.prepare(%{@params | format: %{borders: %{bottom: %{style: "NONE"}}}})

    assert {:ok, %{requests: [%{"updateBorders" => borders}]}} =
             Formatting.requests(prepared, metadata())

    assert Map.keys(borders) |> Enum.sort() == ["bottom", "range"]

    assert {:ok, prepared} =
             Formatting.prepare(%{@params | format: %{number_format: %{type: "TEXT"}}})

    assert {:ok, %{requests: [%{"repeatCell" => repeat}]}} =
             Formatting.requests(prepared, metadata())

    assert repeat["fields"] == "userEnteredFormat.numberFormat.type"
    assert repeat["cell"] == %{"userEnteredFormat" => %{"numberFormat" => %{"type" => "TEXT"}}}
  end

  test "unknown, null, empty and ambiguous style keys are rejected" do
    for format <- [
          nil,
          [],
          "bold",
          %{},
          %{bold: nil},
          %{bold: "false"},
          %{italic: 0},
          %{font_size: 0},
          %{font_size: 1.5},
          %{font_family: " "},
          %{background_color: "red"},
          %{text_color: "#123"},
          %{text_color: "#123456\n"},
          %{horizontal_alignment: "JUSTIFY"},
          %{vertical_alignment: "CENTER"},
          %{wrap_strategy: "BAD"},
          %{wrap_strategy: "WRAP_ALL"},
          %{number_format: %{}},
          %{number_format: %{type: "INVALID"}},
          %{number_format: %{type: "NUMBER", pattern: nil}},
          %{borders: %{}},
          %{borders: %{top: %{}}},
          %{borders: %{diagonal: %{style: "SOLID"}}},
          %{borders: %{top: %{style: "SOLID", color: nil}}},
          %{borders: %{top: %{style: "SOLID", width: 2}}},
          %{requests: []},
          %{bold: true, userEnteredValue: "overwrite"},
          %{"bold" => true, bold: false},
          %{borders: %{top: %{"style" => "DOTTED", style: "SOLID"}}}
        ] do
      assert {:error, %ValidationError{}} = Formatting.prepare(%{@params | format: format}),
             inspect(format)
    end

    for params <- [
          Map.delete(@params, :format),
          Map.put(@params, :source_range, "S!A1"),
          Map.put(@params, :requests, []),
          Map.put(@params, "range", "S!A1")
        ] do
      assert {:error, %ValidationError{}} = Formatting.prepare(params)
    end

    for params <- [
          nil,
          %{},
          %{range: "B4", format: %{bold: true}},
          %{spreadsheet_id: "", range: "S!A1", format: %{bold: true}}
        ] do
      assert {:error, %ValidationError{}} = Formatting.prepare(params)
    end
  end

  test "copying uses prepared source and destination bounds, including zero and quoted titles" do
    assert {:ok, prepared} =
             Formatting.prepare(%{
               spreadsheet_id: "s1",
               source_range: "'Jad''s !'!Z2:AA4",
               range: "'Destination !'!B8:C10"
             })

    assert {:ok, %{requests: [%{"copyPaste" => copy}], applied_fields: ["format"]}} =
             Formatting.requests(prepared, metadata())

    assert copy == %{
             "source" => grid(9, 1, 4, 25, 27),
             "destination" => grid(0, 7, 10, 1, 3),
             "pasteType" => "PASTE_FORMAT"
           }

    refute Jason.encode!(copy) =~ "userEnteredValue"
    refute Jason.encode!(copy) =~ "formula"
  end

  test "invalid copy dimensions and ranges fail during preparation" do
    for source <- [nil, "A1", "S!A:A", "S!B2:A1", "S!A1:B1", "S!A1:A2"] do
      assert {:error, %ValidationError{}} =
               Formatting.prepare(%{
                 spreadsheet_id: "s1",
                 range: "D!A1",
                 source_range: source
               })
    end
  end

  test "metadata must identify the requested spreadsheet and a unique valid tab" do
    assert {:ok, prepared} = Formatting.prepare(@params)

    for spreadsheet <- [
          metadata("wrong"),
          %{spreadsheet_id: "s1", sheets: []},
          %{spreadsheet_id: "s1", sheets: [%{title: "Destination !", sheet_id: -1}]},
          %{spreadsheet_id: "s1", sheets: [%{title: "Destination !", sheet_id: nil}]},
          %{spreadsheet_id: "s1", sheets: [%{title: "Destination !", sheet_id: "0"}]},
          %{
            spreadsheet_id: "s1",
            sheets: [
              %{title: "Destination !", sheet_id: 0},
              %{title: "Destination !", sheet_id: 1}
            ]
          }
        ] do
      assert {:error, %ValidationError{}} = Formatting.requests(prepared, spreadsheet)
    end
  end

  test "JSON and atom key preparation agree across style subsets and copy dimensions" do
    for bold <- [true, false],
        italic <- [true, false],
        size <- [1, 12, 300],
        keys <- [[:bold], [:italic], [:font_size], [:bold, :italic, :font_size]] do
      params = %{@params | format: Map.take(%{bold: bold, italic: italic, font_size: size}, keys)}

      assert Formatting.prepare(params) ==
               Formatting.prepare(Jason.decode!(Jason.encode!(params)))

      assert {:ok, prepared} = Formatting.prepare(params)
      assert {:ok, result} = Formatting.requests(prepared, metadata())
      assert result.applied_fields == keys |> Enum.map(&to_string/1) |> Enum.sort()
    end

    for height <- [1, 2, 500], first <- [1, 1000] do
      params = %{
        spreadsheet_id: "s1",
        source_range: "'Jad''s !'!AA#{first}:AC#{first + height - 1}",
        range: "'Destination !'!A1:C#{height}"
      }

      assert {:ok, prepared} = Formatting.prepare(params)

      assert Formatting.prepare(params) ==
               Formatting.prepare(Jason.decode!(Jason.encode!(params)))

      assert {:ok, %{requests: [%{"copyPaste" => copy}]}} =
               Formatting.requests(prepared, metadata())

      assert copy["destination"] == grid(0, 0, height, 0, 3)
      assert copy["source"] == grid(9, first - 1, first + height - 1, 26, 29)
    end
  end

  defp metadata(id \\ "s1") do
    Spreadsheet.new!(%{
      spreadsheet_id: id,
      sheets: [
        %{sheet_id: 3, title: "Other"},
        %{sheet_id: 0, title: "Destination !", row_count: 1500, column_count: 50},
        %{sheet_id: 9, title: "Jad's !", row_count: 1500, column_count: 50}
      ]
    })
  end

  defp grid(id, first_row, last_row, first_column, last_column),
    do: %{
      "sheetId" => id,
      "startRowIndex" => first_row,
      "endRowIndex" => last_row,
      "startColumnIndex" => first_column,
      "endColumnIndex" => last_column
    }
end
