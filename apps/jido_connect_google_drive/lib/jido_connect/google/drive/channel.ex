defmodule Jido.Connect.Google.Drive.Channel do
  @moduledoc "Normalized Google Drive push notification channel metadata."

  @schema Zoi.struct(
            __MODULE__,
            %{
              channel_id: Zoi.string(),
              resource_id: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              resource_uri: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              token: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              expiration: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              type: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              address: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              kind: Zoi.string() |> Zoi.nullish() |> Zoi.optional(),
              payload?: Zoi.boolean() |> Zoi.nullish() |> Zoi.optional(),
              params: Zoi.map() |> Zoi.default(%{}),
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
