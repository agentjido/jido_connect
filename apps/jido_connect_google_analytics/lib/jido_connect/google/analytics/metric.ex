defmodule Jido.Connect.Google.Analytics.Metric do
  @moduledoc "Normalized Google Analytics metric descriptor or row value."

  @schema Zoi.struct(
            __MODULE__,
            %{
              name: Zoi.string(),
              value: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              type: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              display_name: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              category: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              expression: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              deprecated_api_names: Zoi.list(Zoi.string()) |> Zoi.default([]),
              blocked_reasons: Zoi.list(Zoi.string()) |> Zoi.default([]),
              custom?: Zoi.boolean() |> Zoi.default(false),
              deprecated?: Zoi.boolean() |> Zoi.default(false),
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
