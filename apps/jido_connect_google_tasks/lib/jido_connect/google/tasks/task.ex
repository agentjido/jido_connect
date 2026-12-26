defmodule Jido.Connect.Google.Tasks.Task do
  @moduledoc "Normalized Google Tasks task metadata."

  alias Jido.Connect.Google.Tasks.Link

  @schema Zoi.struct(
            __MODULE__,
            %{
              task_id: Zoi.string(),
              task_list_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              etag: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              title: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              updated: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              self_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              parent: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              position: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              notes: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              status: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              due: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              completed: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              deleted?: Zoi.boolean() |> Zoi.default(false),
              hidden?: Zoi.boolean() |> Zoi.default(false),
              links: Zoi.list(Link.schema()) |> Zoi.default([]),
              web_view_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              metadata: Zoi.map() |> Zoi.default(%{})
            },
            coerce: true
          )

  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  @doc "Returns the schema for this struct."
  @spec schema() :: Zoi.schema()
  def schema, do: @schema

  @doc "Builds the struct and raises if validation fails."
  @spec new!(map()) :: t()
  def new!(attrs), do: Zoi.parse!(@schema, attrs)

  @doc "Validates the fields and returns the struct or validation errors."
  @spec new(map()) :: {:ok, t()} | {:error, [Zoi.Error.t()]}
  def new(attrs), do: Zoi.parse(@schema, attrs)
end
