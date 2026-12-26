defmodule Jido.Connect.Google.Drive.File do
  @moduledoc "Normalized Google Drive file metadata."

  @schema Zoi.struct(
            __MODULE__,
            %{
              file_id: Zoi.string(),
              name: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              mime_type: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              description: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              web_view_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              web_content_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              icon_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              thumbnail_link: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              size: Zoi.integer() |> Zoi.nullish() |> Zoi.optional(),
              md5_checksum: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              created_time: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              modified_time: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              parents: Zoi.list(Zoi.string()) |> Zoi.default([]),
              owners: Zoi.list(Zoi.map()) |> Zoi.default([]),
              shared?: Zoi.boolean() |> Zoi.default(false),
              trashed?: Zoi.boolean() |> Zoi.default(false),
              starred?: Zoi.boolean() |> Zoi.default(false),
              drive_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              resource_key: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              shortcut_target_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              shortcut_target_mime_type: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              shortcut_target_resource_key: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              permissions:
                Zoi.list(Jido.Connect.Google.Drive.Permission.schema()) |> Zoi.default([]),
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
