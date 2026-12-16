defmodule Jido.Connect.FileStorage.MoveRequest do
  @moduledoc """
  Replace all of an item's parents with one destination folder in the same
  connection. The operation returns the resulting item, even if its only
  parent was already the destination.
  """

  @schema Zoi.struct(
            __MODULE__,
            %{
              item_id: Zoi.string() |> Zoi.min(1),
              destination_parent_id: Zoi.string() |> Zoi.min(1)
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
