defmodule Jido.Connect.Catalog.DiscoveryResult do
  @moduledoc "Catalog discovery result with entries plus diagnostics for unavailable connectors."

  alias Jido.Connect.Catalog.{Diagnostic, Entry}

  @schema Zoi.struct(
            __MODULE__,
            %{
              entries: Zoi.list(Entry.schema()) |> Zoi.default([]),
              diagnostics: Zoi.list(Diagnostic.schema()) |> Zoi.default([])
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
end
