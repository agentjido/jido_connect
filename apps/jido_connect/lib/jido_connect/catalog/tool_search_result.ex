defmodule Jido.Connect.Catalog.ToolSearchResult do
  @moduledoc "Ranked catalog tool search result."

  alias Jido.Connect.Catalog.{ItemSearchResult, ToolEntry}

  @schema Zoi.struct(
            __MODULE__,
            %{
              tool: ToolEntry.schema(),
              score: Zoi.integer() |> Zoi.default(0),
              matched_fields: Zoi.list(Zoi.atom()) |> Zoi.default([]),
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
  def new!(attrs), do: Zoi.parse!(@schema, attrs)

  @doc "Builds the struct from attributes."
  @spec new(map()) :: {:ok, t()} | {:error, [Zoi.Error.t()]}
  def new(attrs), do: Zoi.parse(@schema, attrs)

  @doc false
  @spec from_item_search_result(ItemSearchResult.t()) :: t()
  def from_item_search_result(%ItemSearchResult{} = result) do
    new!(%{
      tool: ToolEntry.from_item(result.item),
      score: result.score,
      matched_fields: result.matched_fields,
      metadata: result.metadata
    })
  end
end
