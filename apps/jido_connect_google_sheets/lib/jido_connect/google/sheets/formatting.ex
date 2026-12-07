defmodule Jido.Connect.Google.Sheets.Formatting do
  @moduledoc """
  Shared Google Sheets cell-format schema and pure request preparation.

  Preparation validates semantic inputs and parses each supplied range once.
  Request construction consumes those bounds and normalized spreadsheet metadata;
  it never reads cell styles, resolves credentials or performs provider calls.
  """

  alias Jido.Connect.{Data, Error}
  alias Jido.Connect.Error.ValidationError
  alias Jido.Connect.Google.Sheets.Range

  @cell_paths %{
    background_color: ["backgroundColorStyle"],
    text_color: ["textFormat", "foregroundColorStyle"],
    bold: ["textFormat", "bold"],
    italic: ["textFormat", "italic"],
    font_size: ["textFormat", "fontSize"],
    font_family: ["textFormat", "fontFamily"],
    horizontal_alignment: ["horizontalAlignment"],
    vertical_alignment: ["verticalAlignment"],
    wrap_strategy: ["wrapStrategy"]
  }
  @border_edges %{
    top: "top",
    bottom: "bottom",
    left: "left",
    right: "right",
    inner_horizontal: "innerHorizontal",
    inner_vertical: "innerVertical"
  }

  @color Zoi.string(description: "RGB hex color, for example #FFFF00.")
         |> Zoi.length(7)
         |> Zoi.regex(~r/^#[0-9A-Fa-f]{6}$/)
  @nonempty_string Zoi.string() |> Zoi.regex(~r/\S/u)
  @border Zoi.object(
            %{
              style:
                Zoi.enum(~w(NONE DOTTED DASHED SOLID SOLID_MEDIUM SOLID_THICK DOUBLE),
                  description: "Border style; NONE clears only this named edge."
                ),
              color: @color |> Zoi.optional()
            },
            unrecognized_keys: :error
          )
  @borders Zoi.object(
             %{
               top: @border |> Zoi.optional(),
               bottom: @border |> Zoi.optional(),
               left: @border |> Zoi.optional(),
               right: @border |> Zoi.optional(),
               inner_horizontal: @border |> Zoi.optional(),
               inner_vertical: @border |> Zoi.optional()
             },
             unrecognized_keys: :error
           )
           |> Zoi.refine({__MODULE__, :validate_nonempty_format, []})
  @number_format Zoi.object(
                   %{
                     type:
                       Zoi.enum(~w(TEXT NUMBER PERCENT CURRENCY DATE TIME DATE_TIME SCIENTIFIC)),
                     pattern:
                       Zoi.string(
                         description:
                           "Optional display pattern, for example 0.00; omission preserves the current pattern."
                       )
                       |> Zoi.optional()
                   },
                   unrecognized_keys: :error
                 )
  @format Zoi.object(
            %{
              background_color: @color |> Zoi.optional(),
              text_color: @color |> Zoi.optional(),
              bold:
                Zoi.boolean(description: "Explicit false removes bold; omission preserves it.")
                |> Zoi.optional(),
              italic:
                Zoi.boolean(description: "Explicit false removes italic; omission preserves it.")
                |> Zoi.optional(),
              font_size:
                Zoi.integer(description: "Positive font size in points, for example 12.")
                |> Zoi.gt(0)
                |> Zoi.optional(),
              font_family:
                Zoi.string(description: "Nonempty font family, for example Arial.")
                |> Zoi.regex(~r/\S/u)
                |> Zoi.optional(),
              horizontal_alignment: Zoi.enum(~w(LEFT CENTER RIGHT)) |> Zoi.optional(),
              vertical_alignment: Zoi.enum(~w(TOP MIDDLE BOTTOM)) |> Zoi.optional(),
              wrap_strategy: Zoi.enum(~w(OVERFLOW_CELL LEGACY_WRAP CLIP WRAP)) |> Zoi.optional(),
              number_format: @number_format |> Zoi.optional(),
              borders: @borders |> Zoi.optional()
            },
            unrecognized_keys: :error,
            description:
              "Explicit styles; provide only when source_range is omitted. Highlight example: range=Sheet1!B4, format={background_color: '#FFFF00'}. Omitted styles remain unchanged.",
            example: %{background_color: "#FFFF00"}
          )
          |> Zoi.refine({__MODULE__, :validate_nonempty_format, []})

  @input_schema Zoi.object(
                  %{
                    spreadsheet_id: @nonempty_string,
                    range: @nonempty_string,
                    format: @format |> Zoi.optional(),
                    source_range: @nonempty_string |> Zoi.optional()
                  },
                  unrecognized_keys: :error
                )

  @doc "The authoritative typed schema for nonempty explicit cell formatting."
  @spec format_schema() :: Zoi.schema()
  def format_schema, do: @format

  @doc "Validates formatting inputs and retains each parsed source/destination range."
  @spec prepare(term()) :: {:ok, map()} | {:error, ValidationError.t()}
  def prepare(input) do
    with {:ok, params} <-
           canonical_object(input, [:spreadsheet_id, :range, :format, :source_range]),
         {:ok, params} <- normalize_format(params),
         {:ok, params} <- Zoi.parse(@input_schema, params),
         :ok <- validate_mode(params),
         {:ok, destination} <- Range.parse_a1(Data.get(params, :range)),
         {:ok, source} <- parse_source(params),
         :ok <- matching_dimensions(source, destination) do
      {:ok,
       %{
         spreadsheet_id: Data.get(params, :spreadsheet_id),
         destination: destination,
         source: source,
         format: Data.get(params, :format)
       }}
    else
      {:error, %ValidationError{}} = error -> error
      {:error, _} -> invalid("Invalid cell formatting input", :invalid_sheet_format)
    end
  end

  @doc "Builds bounded requests from prepared inputs and normalized tab metadata."
  @spec requests(map(), map()) :: {:ok, map()} | {:error, ValidationError.t()}
  def requests(prepared, metadata) do
    with true <- Data.get(metadata, :spreadsheet_id) == prepared.spreadsheet_id,
         sheets when is_list(sheets) <- Data.get(metadata, :sheets),
         {:ok, destination_id} <- sheet_id(sheets, prepared.destination.sheet),
         {:ok, source_id} <- source_sheet_id(sheets, prepared.source) do
      {:ok, build_requests(prepared, destination_id, source_id)}
    else
      {:error, _} = error ->
        error

      _ ->
        invalid(
          "Spreadsheet metadata does not match the formatting request",
          :invalid_sheet_metadata
        )
    end
  end

  @doc "Rejects empty style objects; omitted styles never become reset operations."
  @spec validate_nonempty_format(map(), keyword()) :: :ok | {:error, String.t()}
  def validate_nonempty_format(format, _opts) do
    if map_size(format) > 0, do: :ok, else: {:error, "supply at least one explicit style"}
  end

  defp validate_mode(params) do
    if Map.has_key?(params, :format) != Map.has_key?(params, :source_range),
      do: :ok,
      else: invalid("Provide exactly one of format or source_range", :invalid_sheet_format_mode)
  end

  defp parse_source(params) do
    case Map.fetch(params, :source_range) do
      {:ok, source} -> Range.parse_a1(source)
      :error -> {:ok, nil}
    end
  end

  defp matching_dimensions(nil, _destination), do: :ok

  defp matching_dimensions(source, destination) do
    if Range.dimensions(source) == Range.dimensions(destination),
      do: :ok,
      else:
        invalid(
          "Source and destination must have matching dimensions",
          :sheet_range_dimension_mismatch
        )
  end

  defp normalize_format(params) do
    case Map.fetch(params, :format) do
      :error ->
        {:ok, params}

      {:ok, format} ->
        with {:ok, format} <-
               canonical_object(format, Map.keys(@cell_paths) ++ [:number_format, :borders]),
             {:ok, format} <- normalize_nested_styles(format) do
          {:ok, Map.put(params, :format, format)}
        end
    end
  end

  defp normalize_nested_styles(format) do
    Enum.reduce_while(format, {:ok, %{}}, fn {key, value}, {:ok, normalized} ->
      case normalize_style(key, value) do
        {:ok, value} -> {:cont, {:ok, Map.put(normalized, key, value)}}
        {:error, _} = error -> {:halt, error}
      end
    end)
  end

  defp normalize_style(:number_format, value), do: canonical_object(value, [:type, :pattern])

  defp normalize_style(:borders, value) do
    with {:ok, borders} <- canonical_object(value, Map.keys(@border_edges)) do
      Enum.reduce_while(borders, {:ok, %{}}, fn {edge, border}, {:ok, normalized} ->
        case canonical_object(border, [:style, :color]) do
          {:ok, border} -> {:cont, {:ok, Map.put(normalized, edge, border)}}
          {:error, _} = error -> {:halt, error}
        end
      end)
    end
  end

  defp normalize_style(_key, value), do: {:ok, value}

  defp canonical_object(value, keys) when is_map(value) and not is_struct(value) do
    Enum.reduce_while(value, {:ok, %{}}, fn {key, entry}, {:ok, normalized} ->
      canonical = Enum.find(keys, &(key == &1 or key == Atom.to_string(&1)))

      if canonical && not Map.has_key?(normalized, canonical) do
        {:cont, {:ok, Map.put(normalized, canonical, entry)}}
      else
        {:halt, invalid("Unknown or duplicate formatting field", :invalid_sheet_format)}
      end
    end)
  end

  defp canonical_object(_, _),
    do: invalid("Formatting fields must be objects", :invalid_sheet_format)

  defp source_sheet_id(_sheets, nil), do: {:ok, nil}
  defp source_sheet_id(sheets, source), do: sheet_id(sheets, source.sheet)

  defp sheet_id(sheets, title) do
    case Enum.filter(sheets, &(Data.get(&1, :title) == title)) do
      [sheet] ->
        case Data.get(sheet, :sheet_id) do
          id when is_integer(id) and id >= 0 -> {:ok, id}
          _ -> invalid("The requested tab has an invalid ID", :invalid_sheet_id)
        end

      [] ->
        invalid("The requested tab was not found", :sheet_not_found)

      _ ->
        invalid("The requested tab title is ambiguous", :ambiguous_sheet_title)
    end
  end

  defp build_requests(%{source: %Range{} = source} = prepared, destination_id, source_id) do
    %{
      requests: [
        %{
          "copyPaste" => %{
            "source" => grid(source, source_id),
            "destination" => grid(prepared.destination, destination_id),
            "pasteType" => "PASTE_FORMAT"
          }
        }
      ],
      applied_fields: ["format"]
    }
  end

  defp build_requests(prepared, destination_id, nil) do
    {cell, masks, borders} =
      Enum.reduce(prepared.format, {%{}, [], %{}}, fn
        {:borders, borders}, {cell, masks, _} ->
          {cell, masks, compile_borders(borders)}

        {:number_format, number}, {cell, masks, borders} ->
          number = Map.new(number, fn {key, value} -> {Atom.to_string(key), value} end)
          paths = Enum.map(Map.keys(number), &("userEnteredFormat.numberFormat." <> &1))
          {Map.put(cell, "numberFormat", number), paths ++ masks, borders}

        {key, value}, {cell, masks, borders} ->
          path = Map.fetch!(@cell_paths, key)
          value = if key in [:background_color, :text_color], do: color_style(value), else: value

          {put_path(cell, path, value), [Enum.join(["userEnteredFormat" | path], ".") | masks],
           borders}
      end)

    grid = grid(prepared.destination, destination_id)

    %{
      requests: cell_requests(grid, cell, masks) ++ border_requests(grid, borders),
      applied_fields: prepared.format |> Map.keys() |> Enum.map(&Atom.to_string/1) |> Enum.sort()
    }
  end

  defp compile_borders(borders) do
    Map.new(borders, fn {edge, border} ->
      compiled = %{"style" => border.style}

      compiled =
        case Map.fetch(border, :color) do
          {:ok, color} -> Map.put(compiled, "colorStyle", color_style(color))
          :error -> compiled
        end

      {Map.fetch!(@border_edges, edge), compiled}
    end)
  end

  defp color_style("#" <> hex) do
    [red, green, blue] =
      for <<component::binary-size(2) <- hex>>, do: String.to_integer(component, 16) / 255

    %{"rgbColor" => %{"red" => red, "green" => green, "blue" => blue}}
  end

  defp put_path(map, [key], value), do: Map.put(map, key, value)

  defp put_path(map, [key | rest], value),
    do: Map.put(map, key, put_path(Map.get(map, key, %{}), rest, value))

  defp cell_requests(_grid, cell, _masks) when map_size(cell) == 0, do: []

  defp cell_requests(grid, cell, masks),
    do: [
      %{
        "repeatCell" => %{
          "range" => grid,
          "cell" => %{"userEnteredFormat" => cell},
          "fields" => masks |> Enum.sort() |> Enum.join(",")
        }
      }
    ]

  defp border_requests(_grid, borders) when map_size(borders) == 0, do: []
  defp border_requests(grid, borders), do: [%{"updateBorders" => Map.put(borders, "range", grid)}]

  defp grid(range, sheet_id) do
    %{
      "sheetId" => sheet_id,
      "startRowIndex" => range.start_row,
      "endRowIndex" => range.end_row,
      "startColumnIndex" => range.start_column,
      "endColumnIndex" => range.end_column
    }
  end

  defp invalid(message, reason), do: {:error, Error.validation(message, reason: reason)}
end
