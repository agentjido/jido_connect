defmodule Jido.Connect.FileStorage.Page do
  @moduledoc """
  One page of item objects. Only `nil` ends pagination. A page may contain
  zero items and still carry a cursor, which must be returned unchanged on
  the next request.
  """

  alias Jido.Connect.FileStorage.Item

  @items_schema Zoi.list(Item.object_schema())
  @token_schema Zoi.string() |> Zoi.nullable()
  @schema Zoi.struct(
            __MODULE__,
            %{items: @items_schema, next_page_token: @token_schema},
            coerce: true,
            unrecognized_keys: :error
          )
  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def items_schema, do: @items_schema
  def token_schema, do: @token_schema
  def new(attrs), do: Zoi.parse(@schema, attrs)
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
end
