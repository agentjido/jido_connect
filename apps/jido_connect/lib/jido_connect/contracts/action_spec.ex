defmodule Jido.Connect.ActionSpec do
  @moduledoc "Provider action contract."

  alias Jido.Connect.{Field, Schema}

  @schema Zoi.struct(
            __MODULE__,
            %{
              id: Zoi.string(),
              name: Zoi.atom(),
              label: Zoi.string(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              tags: Zoi.list(Zoi.atom()) |> Zoi.default([]),
              resource: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              verb: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              data_classification: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              auth_profile: Zoi.atom(),
              auth_profiles: Zoi.list(Zoi.atom()) |> Zoi.default([]),
              policies: Zoi.list(Zoi.atom()) |> Zoi.default([]),
              host_policy_required?: Zoi.boolean() |> Zoi.default(false),
              handler: Zoi.module(),
              preview: Zoi.module() |> Zoi.nullish() |> Zoi.optional(),
              input: Zoi.list(Field.schema()) |> Zoi.default([]),
              output: Zoi.list(Field.schema()) |> Zoi.default([]),
              input_schema: Zoi.any(),
              input_json_schema_overlay: Zoi.map() |> Zoi.default(%{}),
              output_schema: Zoi.any(),
              scopes: Zoi.list(Zoi.string()) |> Zoi.default([]),
              scope_resolver: Zoi.module() |> Zoi.nullish() |> Zoi.optional(),
              mutation?: Zoi.boolean() |> Zoi.default(false),
              provider_idempotency?: Zoi.boolean() |> Zoi.default(false),
              risk: Zoi.atom() |> Zoi.default(:read),
              confirmation: Zoi.atom() |> Zoi.default(:none),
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
    action = Zoi.parse!(@schema, attrs)
    Schema.validate_unique_fields!(action.input)
    Schema.validate_unique_fields!(action.output)
    action
  end

  @doc "Builds the struct from attributes, returning the raised error on invalid input."
  @spec new(map()) :: {:ok, t()} | {:error, Exception.t()}
  def new(attrs) do
    {:ok, new!(attrs)}
  rescue
    error -> {:error, error}
  end
end
