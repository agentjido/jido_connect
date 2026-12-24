defmodule Jido.Connect.NamedSchema do
  @moduledoc "Reusable named schema declared by an integration."

  alias Jido.Connect.{Field, Schema}

  @schema Zoi.struct(
            __MODULE__,
            %{
              id: Zoi.atom(),
              label: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              fields: Zoi.list(Field.schema()) |> Zoi.default([]),
              zoi_schema: Zoi.any(),
              metadata: Zoi.map() |> Zoi.default(%{})
            },
            coerce: true
          )

  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  @doc "Returns the Zoi schema for this struct."
  @spec schema() :: Zoi.schema()
  def schema, do: @schema

  @doc "Builds the struct from attributes. Raises on invalid input."
  @spec new!(map()) :: t()
  def new!(attrs) do
    schema = Zoi.parse!(@schema, attrs)
    Schema.validate_unique_fields!(schema.fields)
    schema
  end

  @doc "Builds the struct from attributes, returning the raised error on invalid input."
  @spec new(map()) :: {:ok, t()} | {:error, Exception.t()}
  def new(attrs) do
    {:ok, new!(attrs)}
  rescue
    error -> {:error, error}
  end
end
