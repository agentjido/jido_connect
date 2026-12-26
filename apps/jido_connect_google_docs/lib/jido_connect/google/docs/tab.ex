defmodule Jido.Connect.Google.Docs.Tab do
  @moduledoc """
  Normalized Google Docs tab: ID and title from the tab's `tabProperties`,
  body from its `documentTab`, and its nested child tabs as `Tab` structs.
  """

  @schema Zoi.struct(
            __MODULE__,
            %{
              tab_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              title: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              body: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              child_tabs: Zoi.list(Zoi.lazy({__MODULE__, :schema, []})) |> Zoi.default([]),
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
