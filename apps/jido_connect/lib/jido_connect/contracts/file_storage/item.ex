defmodule Jido.Connect.FileStorage.Item do
  @moduledoc """
  Provider-neutral file or folder metadata. `id` and `parent_ids` are opaque
  identifiers in the same connection. `parent_ids` is empty when no parent is
  reported. Timestamps, when available, are RFC 3339 strings.

  `permissions` is `nil` when ACLs were not requested or the provider did not
  return them, and `[]` for an explicitly returned empty ACL projection.
  `owners` contains provider-reported owner summaries, or `[]` when no
  owners are reported. An owner's optional `id` is opaque and provider-scoped.
  """

  alias Jido.Connect.FileStorage.Permission

  @kinds ["file", "folder"]
  @owner_schema Zoi.object(
                  %{
                    id: Zoi.string() |> Zoi.nullish(),
                    display_name: Zoi.string() |> Zoi.nullish(),
                    email: Zoi.string() |> Zoi.nullish(),
                    avatar_url: Zoi.string() |> Zoi.nullish()
                  },
                  coerce: true,
                  unrecognized_keys: :error
                )

  @fields %{
    id: Zoi.string() |> Zoi.min(1),
    name: Zoi.string(),
    kind: Zoi.enum(@kinds),
    mime_type: Zoi.string() |> Zoi.nullish(),
    parent_ids: Zoi.list(Zoi.string()) |> Zoi.default([]),
    web_url: Zoi.string() |> Zoi.nullish(),
    icon_url: Zoi.string() |> Zoi.nullish(),
    description: Zoi.string() |> Zoi.nullish(),
    owners: Zoi.list(@owner_schema) |> Zoi.default([]),
    size_bytes: Zoi.integer() |> Zoi.min(0) |> Zoi.nullish(),
    created_at: Zoi.string() |> Zoi.nullish(),
    modified_at: Zoi.string() |> Zoi.nullish(),
    shared: Zoi.boolean() |> Zoi.nullish(),
    trashed: Zoi.boolean() |> Zoi.nullish(),
    permissions: Zoi.list(Permission.object_schema()) |> Zoi.nullish()
  }

  @schema Zoi.struct(__MODULE__, @fields, coerce: true, unrecognized_keys: :error)
  @object_schema Zoi.object(@fields, coerce: true, unrecognized_keys: :error)
  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def object_schema, do: @object_schema
  def kinds, do: @kinds
  def new(attrs), do: Zoi.parse(@schema, attrs)
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
end
