defmodule Jido.Connect.MCP.ToolResult do
  @moduledoc "Normalized MCP tool call result exposed by the bridge."

  alias Jido.Connect.Data

  @schema Zoi.struct(
            __MODULE__,
            %{
              endpoint_id: Zoi.string(),
              tool_name: Zoi.string(),
              content: Zoi.list(Zoi.map()) |> Zoi.default([]),
              is_error?: Zoi.boolean() |> Zoi.default(false),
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

  @doc "Builds a result from a raw MCP `tools/call` response map. Raises on invalid input."
  @spec from_mcp(atom() | String.t(), String.t(), map()) :: t()
  def from_mcp(endpoint_id, tool_name, %{} = data) do
    new!(%{
      endpoint_id: to_string(endpoint_id),
      tool_name: tool_name,
      content: Data.get(data, "content", []),
      is_error?: Data.get(data, "isError", false),
      raw: data
    })
  end

  @doc "Returns the result as a plain map with atom keys."
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = result) do
    %{
      endpoint_id: result.endpoint_id,
      tool_name: result.tool_name,
      content: result.content,
      is_error?: result.is_error?,
      raw: result.raw
    }
  end
end
