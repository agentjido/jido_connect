defmodule Jido.Connect.MCP.Tool do
  @moduledoc "Normalized MCP tool metadata exposed by the bridge."

  alias Jido.Connect.Data

  @schema Zoi.struct(
            __MODULE__,
            %{
              name: Zoi.string(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              input_schema: Zoi.map() |> Zoi.default(%{}),
              schema_hash: Zoi.string() |> Zoi.default(""),
              annotations: Zoi.map() |> Zoi.default(%{}),
              raw: Zoi.map() |> Zoi.default(%{})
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

  @doc "Builds a tool from a raw MCP tool map and hashes its input schema. Raises on invalid input."
  @spec from_mcp(map()) :: t()
  def from_mcp(%{} = tool) do
    input_schema = get(tool, "inputSchema", %{})

    new!(%{
      name: get(tool, "name"),
      description: get(tool, "description"),
      input_schema: input_schema,
      schema_hash: schema_hash(input_schema),
      annotations: get(tool, "annotations", %{}),
      raw: tool
    })
  end

  @doc "Returns the tool as a plain map with atom keys."
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = tool) do
    %{
      name: tool.name,
      description: tool.description,
      input_schema: tool.input_schema,
      schema_hash: tool.schema_hash,
      annotations: tool.annotations,
      raw: tool.raw
    }
  end

  @doc "Returns a stable SHA-256 hash for an MCP tool input schema."
  @spec schema_hash(map()) :: String.t()
  def schema_hash(schema) when is_map(schema) do
    schema
    |> :erlang.term_to_binary([:deterministic])
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
  end

  defp get(map, key, default \\ nil), do: Data.get(map, key, default)
end
