defmodule Jido.Connect.Google.Sheets.RangeTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ValidationError
  alias Jido.Connect.Google.Sheets.Range

  test "finite qualified ranges retain zero-based exclusive bounds" do
    assert {:ok, %Range{} = range} = Range.parse_a1("'Jad''s ! sheet'!Z2:AA4")
    assert range.sheet == "Jad's ! sheet"
    assert range.a1 == "'Jad''s ! sheet'!Z2:AA4"
    assert range.start_row == 1
    assert range.end_row == 4
    assert range.start_column == 25
    assert range.end_column == 27
    assert Range.dimensions(range) == {3, 2}
  end

  test "invalid, unqualified, open and reversed ranges fail" do
    for value <- [
          nil,
          42,
          %{},
          "",
          "A1",
          "NamedRange",
          "S!A:A",
          "S!A1:B",
          "S!A0",
          "S!A01",
          "S!A2147483648",
          "S!ZZZZZZZ1",
          "S!B2:A3",
          "S!A3:B2",
          "!A1",
          "''!A1",
          "Q 1!A1",
          "Jad's!A1",
          "'Bad'quote'!A1",
          "S!A1!B2",
          "S!a1",
          "S!A1\nignored"
        ] do
      assert {:error, %ValidationError{}} = Range.parse_a1(value), inspect(value)
    end
  end

  test "row and multi-letter column dimensions hold across offsets and lengths" do
    for row <- [1, 2, 99, 100_000],
        height <- [1, 2, 1000],
        {column, first, last} <- [{"A", 0, 1}, {"Z", 25, 26}, {"AA", 26, 27}, {"ZZ", 701, 702}] do
      assert {:ok, range} = Range.parse_a1("'A!B'!#{column}#{row}:#{column}#{row + height - 1}")
      assert range.start_row == row - 1
      assert range.end_row == row + height - 1
      assert range.start_column == first
      assert range.end_column == last
      assert Range.dimensions(range) == {height, 1}
    end
  end

  test "existing constructors retain their unparsed range contract" do
    assert {:ok, %Range{a1: "A1", sheet: nil, start_row: nil}} = Range.new(%{a1: "A1"})
    assert %Range{a1: "Sheet1!A:A"} = Range.new!(%{a1: "Sheet1!A:A"})
  end

  test "single cells and rectangles retain the original parser scenarios" do
    assert {:ok, range} = Range.parse_a1("Sheet1!B4")

    assert {range.sheet, range.start_row, range.end_row, range.start_column, range.end_column} ==
             {"Sheet1", 3, 4, 1, 2}

    assert {:ok, range} = Range.parse_a1("'Quarter 1'!A1:AA12")

    assert {range.sheet, range.start_row, range.end_row, range.start_column, range.end_column} ==
             {"Quarter 1", 0, 12, 0, 27}
  end
end
