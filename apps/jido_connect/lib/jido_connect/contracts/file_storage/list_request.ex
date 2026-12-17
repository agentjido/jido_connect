defmodule Jido.Connect.FileStorage.ListRequest do
  @moduledoc """
  Request for one page of accessible items. A `parent_id` scopes the default
  listing to its direct children. Without one the provider selects its
  default browse scope. `include_shared` opts in to items shared with the
  connection beyond the current browse scope where supported. Omit `kind`
  to return both file and folder items. `trashed` defaults to `false` (only
  non-trashed items); set it to `true` to list only trashed items.
  """

  alias Jido.Connect.FileStorage.Item

  @default_page_size 25
  @max_page_size 100
  @schema Zoi.struct(
            __MODULE__,
            %{
              parent_id: Zoi.string() |> Zoi.min(1) |> Zoi.optional(),
              kind: Zoi.enum(Item.kinds()) |> Zoi.optional(),
              page_size:
                Zoi.integer()
                |> Zoi.min(1)
                |> Zoi.max(@max_page_size)
                |> Zoi.default(@default_page_size),
              page_token: Zoi.string() |> Zoi.optional(),
              trashed: Zoi.boolean() |> Zoi.default(false),
              include_shared: Zoi.boolean() |> Zoi.default(false),
              include_permissions: Zoi.boolean() |> Zoi.default(false)
            },
            coerce: true,
            unrecognized_keys: :error
          )
  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def default_page_size, do: @default_page_size
  def max_page_size, do: @max_page_size
  def new(attrs), do: Zoi.parse(@schema, attrs)
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
end
