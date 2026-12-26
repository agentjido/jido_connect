defmodule Jido.Connect.Google.Sheets.ValueRange do
  @moduledoc "Normalized Google Sheets value range."

  @schema Zoi.struct(
            __MODULE__,
            %{
              spreadsheet_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              range: Zoi.string(),
              major_dimension: Zoi.enum(["ROWS", "COLUMNS"]) |> Zoi.default("ROWS"),
              values: Zoi.list(Zoi.list(Zoi.any())) |> Zoi.default([]),
              metadata: Zoi.map() |> Zoi.default(%{})
            },
            coerce: true
          )

  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  @doc "Returns the schema for this struct."
  @spec schema() :: Zoi.schema()
  def schema, do: @schema

  @doc "Builds the struct and raises if validation fails."
  @spec new!(map()) :: t()
  def new!(attrs), do: Zoi.parse!(@schema, attrs)

  @doc "Validates the fields and returns the struct or validation errors."
  @spec new(map()) :: {:ok, t()} | {:error, [Zoi.Error.t()]}
  def new(attrs), do: Zoi.parse(@schema, attrs)
end
