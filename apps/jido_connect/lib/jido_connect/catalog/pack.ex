defmodule Jido.Connect.Catalog.Pack do
  @moduledoc """
  Storage-free curated catalog view.

  Packs are data/configuration only. Hosts can keep them in app config,
  database rows, feature flags, or any other storage layer and pass them into
  catalog calls when they want to expose a restricted subset of tools.

  Pack filters accept the supported provider and item keys. Unknown keys are
  errors. A pack has the same restrictions before and after JSON storage.
  """

  alias Jido.Connect.{Data, Error, Sanitizer}

  alias Jido.Connect.Catalog.{
    Item,
    ItemLookup,
    ItemSearchResult,
    ToolEntry,
    ToolLookup,
    ToolSearchResult
  }

  @filter_keys [
    :status,
    :category,
    :visibility,
    :package,
    :tag,
    :provider,
    :type,
    :resource,
    :verb,
    :data_classification,
    :risk,
    :confirmation,
    :auth_kind,
    :auth_profile,
    :scope,
    :tool_tag,
    :tool
  ]

  @schema Zoi.struct(
            __MODULE__,
            %{
              id: Zoi.any(description: "Stable pack id"),
              label:
                Zoi.string(description: "Human-facing pack label")
                |> Zoi.nullish()
                |> Zoi.optional(),
              description:
                Zoi.string(description: "Human-facing pack description")
                |> Zoi.nullish()
                |> Zoi.optional(),
              filters: Zoi.map(description: "Restrictive catalog filters") |> Zoi.default(%{}),
              allowed_tools:
                Zoi.list(Zoi.any(), description: "Optional allow-list of tool refs")
                |> Zoi.default([]),
              metadata: Zoi.map(description: "Host-owned metadata") |> Zoi.default(%{})
            },
            coerce: true
          )

  @type t :: unquote(Zoi.type_spec(@schema))
  @enforce_keys Zoi.Struct.enforce_keys(@schema)
  defstruct Zoi.Struct.struct_fields(@schema)

  @doc "Returns the Zoi schema for a catalog pack."
  @spec schema() :: Zoi.schema()
  def schema, do: @schema

  @doc "Builds a catalog pack or returns a validation error."
  @spec new(map()) :: {:ok, t()} | {:error, [Zoi.Error.t()] | Error.error()}
  def new(attrs) do
    with {:ok, pack} <- Zoi.parse(@schema, attrs),
         :ok <- validate_filter_keys(pack.filters) do
      {:ok, pack}
    end
  end

  @doc "Builds a catalog pack or raises on invalid data."
  @spec new!(map()) :: t()
  def new!(attrs) do
    pack = Zoi.parse!(@schema, attrs)
    validate_filter_keys!(pack.filters)
    pack
  end

  @doc "Resolves one supplied reviewed pack without pack discovery."
  @spec resolve_exact(t() | map()) :: {:ok, t()} | {:error, Error.error()}
  def resolve_exact(%__MODULE__{} = pack) do
    with :ok <- validate_filter_keys(pack.filters), do: {:ok, normalize_pack(pack)}
  end

  def resolve_exact(%{} = attrs) do
    attrs
    |> new()
    |> case do
      {:ok, pack} -> {:ok, normalize_pack(pack)}
      {:error, errors} -> invalid_pack(attrs, errors)
    end
  end

  def resolve_exact(pack_ref) do
    {:error,
     Error.validation("Reviewed catalog requires one supplied pack",
       reason: :invalid_reviewed_pack,
       subject: pack_ref
     )}
  end

  @doc "Returns the public, policy-relevant provenance for a reviewed pack."
  @spec reviewed_provenance(t()) :: map()
  def reviewed_provenance(%__MODULE__{} = pack) do
    %{
      id: pack.id,
      label: pack.label,
      description: pack.description,
      filters: reviewed_filters(pack.filters),
      allowed_tools: pack.allowed_tools
    }
  end

  @doc false
  @spec validate_reviewed_tools(t(), [ToolEntry.t()]) :: :ok | {:error, Error.error()}
  def validate_reviewed_tools(%__MODULE__{} = pack, tools) do
    Enum.reduce_while(pack.allowed_tools, :ok, fn tool_ref, :ok ->
      case ToolLookup.lookup(tools, tool_ref) do
        {:ok, %ToolEntry{type: :action}} ->
          {:cont, :ok}

        {:ok, %ToolEntry{type: :trigger}} ->
          {:halt,
           {:error,
            Error.validation("Reviewed catalog packs cannot select triggers",
              reason: :trigger_not_executable,
              subject: tool_ref,
              details: %{pack: pack.id}
            )}}

        {:error, %Error.ValidationError{reason: :ambiguous_tool}} ->
          {:halt,
           {:error,
            Error.validation("Reviewed pack action must identify one exact action",
              reason: :ambiguous_pack_action,
              subject: tool_ref,
              details: %{pack: pack.id}
            )}}

        {:error, _error} ->
          {:halt,
           {:error,
            Error.validation("Reviewed pack action is missing from the supplied integrations",
              reason: :pack_action_missing,
              subject: tool_ref,
              details: %{pack: pack.id}
            )}}
      end
    end)
  end

  @doc false
  @spec validate_reviewed_items(t(), [Item.t()]) :: :ok | {:error, Error.error()}
  def validate_reviewed_items(%__MODULE__{} = pack, items) do
    Enum.reduce_while(pack.allowed_tools, :ok, fn item_ref, :ok ->
      case ItemLookup.lookup(items, item_ref) do
        {:ok, %Item{type: :action}} ->
          {:cont, :ok}

        {:ok, %Item{type: :trigger}} ->
          {:halt,
           {:error,
            Error.validation("Reviewed catalog packs cannot select triggers",
              reason: :trigger_not_executable,
              subject: item_ref,
              details: %{pack: pack.id}
            )}}

        {:error, %Error.ValidationError{reason: :ambiguous_item}} ->
          {:halt,
           {:error,
            Error.validation("Reviewed pack action must identify one exact action",
              reason: :ambiguous_pack_action,
              subject: item_ref,
              details: %{pack: pack.id}
            )}}

        {:error, _error} ->
          {:halt,
           {:error,
            Error.validation("Reviewed pack action is missing from the supplied integrations",
              reason: :pack_action_missing,
              subject: item_ref,
              details: %{pack: pack.id}
            )}}
      end
    end)
  end

  @doc false
  @spec resolve(term(), keyword()) :: {:ok, t() | nil} | {:error, Error.error()}
  def resolve(nil, _opts), do: {:ok, nil}
  def resolve("", _opts), do: {:ok, nil}

  def resolve(%__MODULE__{} = pack, _opts) do
    with :ok <- validate_filter_keys(pack.filters), do: {:ok, normalize_pack(pack)}
  end

  def resolve(%{} = attrs, _opts) do
    attrs
    |> maybe_put_default_id()
    |> new()
    |> case do
      {:ok, pack} -> {:ok, normalize_pack(pack)}
      {:error, errors} -> invalid_pack(attrs, errors)
    end
  end

  def resolve(pack_ref, opts) do
    packs = opts |> Keyword.get(:packs, []) |> normalize_packs()

    case packs do
      {:ok, packs} ->
        pack_key = key(pack_ref)

        case Enum.find(packs, &(key(&1.id) == pack_key)) do
          nil ->
            {:error,
             Error.validation("Unknown catalog pack",
               reason: :unknown_pack,
               subject: pack_ref
             )}

          pack ->
            {:ok, pack}
        end

      {:error, error} ->
        {:error, error}
    end
  end

  @doc false
  @spec apply_filters(keyword(), t() | nil) :: keyword()
  def apply_filters(opts, nil), do: opts

  def apply_filters(opts, %__MODULE__{} = pack) do
    opts
    |> Keyword.drop([:pack, :packs])
    |> Keyword.merge(normalize_filter_opts(pack.filters))
  end

  @doc false
  @spec filter_tools([ToolEntry.t()], t() | nil) :: [ToolEntry.t()]
  def filter_tools(tools, nil), do: tools

  def filter_tools(tools, %__MODULE__{} = pack) do
    Enum.filter(tools, &tool_allowed?(pack, &1))
  end

  @doc false
  @spec filter_items([Item.t()], t() | nil) :: [Item.t()]
  def filter_items(items, nil), do: items

  def filter_items(items, %__MODULE__{} = pack) do
    Enum.filter(items, &item_allowed?(pack, &1))
  end

  @doc false
  @spec filter_search_results([ItemSearchResult.t() | ToolSearchResult.t()], t() | nil) ::
          [ItemSearchResult.t() | ToolSearchResult.t()]
  def filter_search_results(results, nil), do: results

  def filter_search_results(results, %__MODULE__{} = pack) do
    Enum.filter(results, &search_result_allowed?(pack, &1))
  end

  @doc false
  @spec require_tool_allowed(t() | nil, ToolEntry.t()) :: :ok | {:error, Error.error()}
  def require_tool_allowed(nil, %ToolEntry{}), do: :ok

  def require_tool_allowed(%__MODULE__{} = pack, %ToolEntry{} = tool) do
    if tool_allowed?(pack, tool) do
      :ok
    else
      {:error,
       Error.validation("Catalog tool is not allowed by pack",
         reason: :tool_not_in_pack,
         subject: tool.id,
         details: %{provider: tool.provider, pack: pack.id}
       )}
    end
  end

  @doc false
  @spec require_item_allowed(t() | nil, Item.t()) :: :ok | {:error, Error.error()}
  def require_item_allowed(nil, %Item{}), do: :ok

  def require_item_allowed(%__MODULE__{} = pack, %Item{} = item) do
    if item_allowed?(pack, item) do
      :ok
    else
      {:error,
       Error.validation("Catalog item is not allowed by pack",
         reason: :item_not_in_pack,
         subject: item.ref,
         details: %{provider: item.provider, type: item.type, id: item.id, pack: pack.id}
       )}
    end
  end

  defp normalize_packs(%{} = packs) do
    packs
    |> Enum.map(fn {id, attrs} -> normalize_pack_attrs(attrs, id) end)
    |> normalize_pack_list()
  end

  defp normalize_packs(packs) when is_list(packs), do: normalize_pack_list(packs)

  defp normalize_packs(other) do
    {:error,
     Error.validation("Invalid catalog packs",
       reason: :invalid_packs,
       details: %{returned: inspect(other)}
     )}
  end

  defp normalize_pack_list(packs) do
    packs
    |> Enum.reduce_while({:ok, []}, fn attrs, {:ok, acc} ->
      case normalize_one_pack(attrs) do
        {:ok, pack} -> {:cont, {:ok, [pack | acc]}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, packs} -> {:ok, Enum.reverse(packs)}
      {:error, error} -> {:error, error}
    end
  end

  defp normalize_one_pack(%__MODULE__{} = pack) do
    with :ok <- validate_filter_keys(pack.filters), do: {:ok, normalize_pack(pack)}
  end

  defp normalize_one_pack(%{} = attrs) do
    attrs
    |> maybe_put_default_id()
    |> new()
    |> case do
      {:ok, pack} -> {:ok, normalize_pack(pack)}
      {:error, errors} -> invalid_pack(attrs, errors)
    end
  end

  defp normalize_one_pack(other), do: invalid_pack(other, :invalid_pack)

  defp normalize_pack_attrs(%__MODULE__{} = pack, _id), do: pack
  defp normalize_pack_attrs(%{} = attrs, id), do: Map.put_new(attrs, :id, id)
  defp normalize_pack_attrs(attrs, id), do: %{id: id, allowed_tools: List.wrap(attrs)}

  defp maybe_put_default_id(%{} = attrs) do
    cond do
      Data.get(attrs, :id) -> attrs
      Data.get(attrs, "id") -> attrs
      true -> attrs
    end
  end

  defp normalize_pack(%__MODULE__{} = pack) do
    %{
      pack
      | id: key(pack.id),
        filters: Map.new(pack.filters || %{}),
        allowed_tools: Enum.map(pack.allowed_tools || [], &allowed_tool_ref/1),
        metadata: Map.new(pack.metadata || %{})
    }
  end

  defp tool_allowed?(%__MODULE__{allowed_tools: []}, %ToolEntry{}), do: true

  defp tool_allowed?(%__MODULE__{} = pack, %ToolEntry{} = tool) do
    allowed = MapSet.new(pack.allowed_tools)

    MapSet.member?(allowed, ToolLookup.tool_id_key(tool.id)) or
      MapSet.member?(allowed, "#{ToolLookup.provider_key(tool.provider)}.#{tool.id}")
  end

  defp item_allowed?(%__MODULE__{allowed_tools: []}, %Item{}), do: true

  defp item_allowed?(%__MODULE__{} = pack, %Item{} = item) do
    allowed = MapSet.new(pack.allowed_tools)

    MapSet.member?(allowed, ItemLookup.item_id_key(item.id)) or
      MapSet.member?(allowed, Item.legacy_ref(item)) or
      MapSet.member?(allowed, item.ref)
  end

  defp search_result_allowed?(pack, %ItemSearchResult{item: item}),
    do: item_allowed?(pack, item)

  defp search_result_allowed?(pack, %ToolSearchResult{tool: tool}),
    do: tool_allowed?(pack, tool)

  defp normalize_filter_opts(filters) when is_map(filters) or is_list(filters) do
    Enum.map(filters, fn {key, value} ->
      case normalize_filter_key(key) do
        {:ok, normalized_key} ->
          {normalized_key, value}

        :error ->
          {:error, error} = unsupported_filter(key)
          raise error
      end
    end)
  end

  defp normalize_filter_opts(_filters), do: []

  defp normalize_filter_key(key) when is_atom(key) do
    if key in @filter_keys, do: {:ok, key}, else: :error
  end

  defp normalize_filter_key(key) when is_binary(key) do
    Enum.find_value(@filter_keys, :error, fn allowed ->
      if Atom.to_string(allowed) == key, do: {:ok, allowed}
    end)
  end

  defp normalize_filter_key(_key), do: :error

  defp validate_filter_keys(filters) when is_map(filters) or is_list(filters) do
    Enum.reduce_while(filters, :ok, fn
      {key, _value}, :ok ->
        case normalize_filter_key(key) do
          {:ok, _normalized_key} -> {:cont, :ok}
          :error -> {:halt, unsupported_filter(key)}
        end

      key, :ok ->
        {:halt, unsupported_filter(key)}
    end)
  end

  defp validate_filter_keys(_filters), do: unsupported_filter(:filters)

  defp validate_filter_keys!(filters) do
    case validate_filter_keys(filters) do
      :ok -> :ok
      {:error, error} -> raise error
    end
  end

  defp unsupported_filter(key) do
    {:error,
     Error.validation("Unsupported catalog pack filter",
       reason: :unsupported_pack_filter,
       subject: key
     )}
  end

  defp reviewed_filters(filters) when is_map(filters) or is_list(filters) do
    filters
    |> normalize_filter_opts()
    |> Map.new()
  end

  defp reviewed_filters(_filters), do: %{}

  defp allowed_tool_ref({provider, tool_id}),
    do: "#{ToolLookup.provider_key(provider)}.#{ToolLookup.tool_id_key(tool_id)}"

  defp allowed_tool_ref({provider, type, item_id}) when type in [:action, :trigger],
    do: Item.ref(ItemLookup.provider_key(provider), type, ItemLookup.item_id_key(item_id))

  defp allowed_tool_ref(%Item{} = item), do: item.ref

  defp allowed_tool_ref(%ToolEntry{} = tool),
    do: "#{ToolLookup.provider_key(tool.provider)}.#{tool.id}"

  defp allowed_tool_ref(ref), do: ToolLookup.tool_id_key(ref)

  defp key(value), do: value |> to_string() |> String.trim()

  defp invalid_pack(subject, errors) do
    {:error,
     Error.validation("Invalid catalog pack",
       reason: :invalid_pack,
       subject: subject,
       details: %{errors: Sanitizer.sanitize(errors, :transport)}
     )}
  end
end
