defmodule Jido.Connect.Jido.RuntimeContext do
  @moduledoc false

  alias Jido.Connect
  alias Jido.Connect.ConnectionSelector
  alias Jido.Connect.Error
  alias Jido.Connect.Jido.{ActionProjection, SensorProjection}
  alias Jido.Connect.RuntimeControls

  @doc false
  @spec integration_context(term()) ::
          {:ok, Connect.Context.t()} | {:error, Error.error() | [Zoi.Error.t()]}
  def integration_context(%Connect.Context{} = context), do: {:ok, context}

  def integration_context(%{integration_context: %Connect.Context{} = context}),
    do: {:ok, context}

  def integration_context(%{context: %Connect.Context{} = context}), do: {:ok, context}

  def integration_context(%{tenant_id: tenant_id, actor: actor} = context) do
    Connect.Context.new(%{
      tenant_id: tenant_id,
      actor: actor,
      connection: Map.get(context, :connection),
      connection_selector: Map.get(context, :connection_selector),
      claims: Map.get(context, :claims, %{}),
      metadata: Map.get(context, :metadata, %{})
    })
  end

  def integration_context(_context), do: {:error, Error.context_required()}

  @doc false
  @spec resolve_connection(
          Connect.Context.t(),
          map(),
          ActionProjection.t() | SensorProjection.t(),
          map()
        ) :: {:ok, Connect.Context.t()} | {:error, Error.error()}
  def resolve_connection(
        %Connect.Context{connection: %Connect.Connection{}} = context,
        _runtime_context,
        _projection,
        _details
      ),
      do: {:ok, context}

  def resolve_connection(
        %Connect.Context{connection_selector: %ConnectionSelector{} = selector} = context,
        runtime_context,
        projection,
        details
      ) do
    resolver = Map.get(runtime_context, :connection_resolver, context.connection_resolver)

    case ConnectionSelector.resolve(selector, resolver, projection, runtime_context) do
      {:ok, %Connect.Connection{} = connection} ->
        if ConnectionSelector.matches_connection?(selector, connection) do
          {:ok, %{context | connection: connection}}
        else
          {:error,
           Error.connection_required(
             Map.merge(details, %{
               connection_selector: selector,
               mismatch: ConnectionSelector.selector_mismatch(selector, connection)
             })
           )}
        end

      {:error, %_{} = error} ->
        {:error, error}

      :error ->
        {:error,
         Error.connection_required(
           Map.merge(details, %{
             connection_selector: selector
           })
         )}
    end
  end

  def resolve_connection(%Connect.Context{} = context, _runtime_context, _projection, _details),
    do: {:ok, context}

  @doc false
  @spec runtime_opts(Connect.Context.t() | map(), Connect.Context.t(), map()) :: map()
  def runtime_opts(runtime_context, integration_context, extra \\ %{})

  def runtime_opts(%Connect.Context{}, integration_context, extra),
    do: runtime_opts(%{}, integration_context, extra)

  def runtime_opts(runtime_context, integration_context, extra) do
    %{
      context: integration_context,
      policy_context: %{}
    }
    |> Map.merge(Map.take(runtime_context, [:credential_resolver, :credential_lease]))
    |> Map.merge(RuntimeControls.from_context(runtime_context))
    |> Map.merge(extra)
  end
end
