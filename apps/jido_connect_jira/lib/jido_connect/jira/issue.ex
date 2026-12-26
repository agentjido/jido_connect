defmodule Jido.Connect.Jira.Issue do
  @moduledoc """
  Normalized Jira issue.

  A field that Jira returns as `null` stays `nil`. A description that renders
  to an empty text stays `""`, apart from a `null` one. `missing_fields`
  lists the requested Jira field keys, such as `"duedate"`, that the payload's
  `fields` object does not contain at all, so a `nil` value can be told apart
  from a field that Jira did not return.
  """

  alias Jido.Connect.Jira.{Status, User}

  @schema Zoi.struct(
            __MODULE__,
            %{
              key: Zoi.string(),
              id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              url: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              summary: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              description_unsupported_nodes:
                Zoi.list(Zoi.string()) |> Zoi.nullish() |> Zoi.optional(),
              description_adf_error: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              status: Status.schema() |> Zoi.nullish() |> Zoi.optional(),
              issue_type: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              project: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              assignee: User.schema() |> Zoi.nullish() |> Zoi.optional(),
              reporter: User.schema() |> Zoi.nullish() |> Zoi.optional(),
              priority: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              labels: Zoi.list(Zoi.string()) |> Zoi.default([]),
              components: Zoi.list(Zoi.map()) |> Zoi.default([]),
              fix_versions: Zoi.list(Zoi.map()) |> Zoi.default([]),
              due_date: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              resolution: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              time_tracking: Zoi.map() |> Zoi.nullish() |> Zoi.optional(),
              created_at: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              updated_at: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              missing_fields: Zoi.list(Zoi.string()) |> Zoi.default([]),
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
