defmodule Jido.Connect.FileStorage.GetRequest do
  @moduledoc "Request for one item by opaque ID, with optional ACL projection."

  @schema Zoi.struct(
            __MODULE__,
            %{
              item_id: Zoi.string() |> Zoi.min(1),
              include_permissions: Zoi.boolean() |> Zoi.default(false)
            },
            coerce: true,
            unrecognized_keys: :error
          )
  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def new(attrs), do: Zoi.parse(@schema, attrs)
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
end
