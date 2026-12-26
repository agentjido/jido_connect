defmodule Jido.Connect.Salesforce.QueryResult do
  @moduledoc "Normalized Salesforce SOQL query result envelope."

  @schema Zoi.struct(
            __MODULE__,
            %{
              total_size: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              done: Zoi.boolean() |> Zoi.default(true),
              next_records_url: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              records: Zoi.list(Zoi.any()) |> Zoi.default([]),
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
