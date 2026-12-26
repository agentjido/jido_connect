defmodule Jido.Connect.PostHog.FlagEvaluation do
  @moduledoc "Normalized PostHog feature flag evaluation result."

  @schema Zoi.struct(
            __MODULE__,
            %{
              flag_key: Zoi.string(),
              enabled: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              variant: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              reason: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              payload: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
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
