defmodule Jido.Connect.Jira.FieldSchema do
  @moduledoc "Normalized Jira field schema entry."

  @schema Zoi.struct(
            __MODULE__,
            %{
              id: Zoi.string(),
              name: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              key: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              custom: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              orderable: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              navigable: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              searchable: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              clause_names: Zoi.list(Zoi.string()) |> Zoi.default([]),
              schema: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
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
