defmodule Jido.Connect.Google.Sheets.Range do
  @moduledoc "Normalized Google Sheets A1 range reference."

  @max_grid_index 2_147_483_647

  @schema Zoi.struct(
            __MODULE__,
            %{
              spreadsheet_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              sheet: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              a1: Zoi.string(),
              start_row: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              end_row: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              start_column: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              end_column: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              metadata: Zoi.map() |> Zoi.default(%{})
            },
            coerce: true
          )

  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
  def new(attrs), do: Zoi.parse(@schema, attrs)

  @doc """
  Parses a finite, sheet-qualified A1 cell or rectangle.

  Bounds are zero-based with exclusive ends. Quoted titles may contain spaces,
  `!` and doubled apostrophes. Open, reversed and unqualified ranges are rejected.
  Existing constructors do not parse or restrict their A1 references.
  """
  @spec parse_a1(term()) :: {:ok, t()} | {:error, Jido.Connect.Error.ValidationError.t()}
  def parse_a1(value) when is_binary(value) do
    pattern =
      ~r/\A(?:'((?:[^']|'')+)'|([\p{L}\p{N}_]+))!([A-Z]{1,7})([1-9][0-9]{0,9})(?::([A-Z]{1,7})([1-9][0-9]{0,9}))?\z/u

    case Regex.run(pattern, String.trim(value), capture: :all_but_first) do
      [quoted, title, column, row | rest] ->
        [last_column, last_row] = if rest == [], do: [column, row], else: rest
        first_column = column_index(column)
        end_column = column_index(last_column) + 1
        first_row = String.to_integer(row) - 1
        end_row = String.to_integer(last_row)

        if first_column < end_column and first_row < end_row and
             end_column <= @max_grid_index and end_row <= @max_grid_index do
          new(%{
            a1: String.trim(value),
            sheet: if(quoted == "", do: title, else: String.replace(quoted, "''", "'")),
            start_row: first_row,
            end_row: end_row,
            start_column: first_column,
            end_column: end_column
          })
        else
          invalid_range()
        end

      _ ->
        invalid_range()
    end
  end

  def parse_a1(_), do: invalid_range()

  @doc "Returns the row and column counts of a parsed finite range."
  @spec dimensions(t()) :: {pos_integer(), pos_integer()}
  def dimensions(%__MODULE__{} = range),
    do: {range.end_row - range.start_row, range.end_column - range.start_column}

  defp column_index(column) do
    column
    |> String.to_charlist()
    |> Enum.reduce(0, fn letter, index -> index * 26 + letter - ?A + 1 end)
    |> Kernel.-(1)
  end

  defp invalid_range do
    {:error,
     Jido.Connect.Error.validation("Range must be a finite, sheet-qualified A1 cell or rectangle",
       reason: :invalid_sheet_range
     )}
  end
end
