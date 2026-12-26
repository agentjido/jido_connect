defmodule Jido.Connect.Notion.ParentRef do
  @moduledoc "Normalized Notion parent reference."

  @schema Zoi.struct(
            __MODULE__,
            %{
              type: Zoi.string(),
              workspace: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              page_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              database_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              block_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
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
