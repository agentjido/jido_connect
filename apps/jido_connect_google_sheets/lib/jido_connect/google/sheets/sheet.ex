defmodule Jido.Connect.Google.Sheets.Sheet do
  @moduledoc "Normalized Google Sheets sheet/tab metadata."

  @schema Zoi.struct(
            __MODULE__,
            %{
              sheet_id: Zoi.integer(),
              title: Zoi.string(),
              index: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              type: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              row_count: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              column_count: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              hidden?: Zoi.boolean() |> Zoi.default(false),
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
