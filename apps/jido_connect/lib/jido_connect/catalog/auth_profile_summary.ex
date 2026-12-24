defmodule Jido.Connect.Catalog.AuthProfileSummary do
  @moduledoc "Catalog-facing auth profile metadata."

  @schema Zoi.struct(
            __MODULE__,
            %{
              id: Zoi.atom(),
              kind: Zoi.atom(),
              label: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              owner: Zoi.atom(),
              subject: Zoi.atom(),
              setup: Zoi.atom() |> Zoi.nullish() |> Zoi.optional(),
              default?: Zoi.boolean() |> Zoi.default(false),
              scopes: Zoi.list(Zoi.string()) |> Zoi.default([]),
              default_scopes: Zoi.list(Zoi.string()) |> Zoi.default([]),
              optional_scopes: Zoi.list(Zoi.string()) |> Zoi.default([]),
              credential_fields: Zoi.list(Zoi.atom()) |> Zoi.default([]),
              lease_fields: Zoi.list(Zoi.atom()) |> Zoi.default([])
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
