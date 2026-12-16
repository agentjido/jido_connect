defmodule Jido.Connect.FileStorage.Permission do
  @moduledoc """
  One provider-reported ACL entry. An opaque `id` identifies the entry or
  grantee in the provider; `email` and `domain` are optional identity hints.

  `role` describes the provider grant, without making an authorization
  decision or establishing group membership. `unknown` is not a grant that
  a consumer can interpret. A non-discoverable grant can still be link-based.
  """

  @fields %{
    id: Zoi.string() |> Zoi.min(1),
    principal_type: Zoi.enum(["user", "group", "domain", "anyone", "unknown"]),
    role: Zoi.enum(["owner", "manager", "editor", "commenter", "viewer", "unknown"]),
    email: Zoi.string() |> Zoi.nullish(),
    domain: Zoi.string() |> Zoi.nullish(),
    display_name: Zoi.string() |> Zoi.nullish(),
    discoverable: Zoi.boolean() |> Zoi.nullish(),
    deleted: Zoi.boolean() |> Zoi.default(false),
    expires_at: Zoi.string() |> Zoi.nullish()
  }

  @schema Zoi.struct(__MODULE__, @fields, coerce: true, unrecognized_keys: :error)
  @object_schema Zoi.object(@fields, coerce: true, unrecognized_keys: :error)
  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  def schema, do: @schema
  def object_schema, do: @object_schema
  def new(attrs), do: Zoi.parse(@schema, attrs)
  def new!(attrs), do: Zoi.parse!(@schema, attrs)
end
