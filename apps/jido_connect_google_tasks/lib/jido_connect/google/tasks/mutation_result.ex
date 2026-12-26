defmodule Jido.Connect.Google.Tasks.MutationResult do
  @moduledoc "Normalized Google Tasks mutation (create / update / delete) result."

  @schema Zoi.struct(
            __MODULE__,
            %{
              operation: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              resource_type: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              resource_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              status: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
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
