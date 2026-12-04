defmodule Jido.Connect.Authorization do
  @moduledoc """
  Runtime authorization helpers shared by generated adapters and host UIs.

  This module keeps provider handlers out of auth policy. It validates the
  host-owned durable connection, the short-lived credential lease, the
  operation's supported auth profiles, and static or dynamic scopes before any
  provider code runs.
  """

  alias Jido.Connect.{
    ActionSpec,
    Connection,
    Context,
    CredentialLease,
    Error,
    Policy,
    ScopeRequirements,
    TriggerSpec
  }

  @type operation :: ActionSpec.t() | TriggerSpec.t() | map()

  @doc """
  Authorizes an operation against context and a credential lease.

  The flow is intentionally strict:

  - lease must be active
  - context must include a connected connection
  - lease connection id and optional binding metadata must match the connection
  - connection profile must be allowed by the operation
  - dynamic required scopes must be present in the lease's effective scopes
  """
  @spec authorize(operation(), map(), Context.t(), CredentialLease.t()) ::
          :ok | {:error, Error.error()}
  @spec authorize(operation(), map(), Context.t(), CredentialLease.t(), keyword() | map()) ::
          :ok | {:error, Error.error()}
  def authorize(operation, input, context, lease, opts \\ [])

  def authorize(operation, input, %Context{} = context, %CredentialLease{} = lease, opts)
      when is_map(input) do
    with :ok <- CredentialLease.require_unexpired(lease),
         {:ok, connection} <- fetch_connection(context, operation),
         :ok <- require_connected(connection, operation),
         :ok <- require_lease_connection(connection, lease),
         :ok <- require_supported_profile(operation, connection),
         :ok <- CredentialLease.validate_connection_binding(lease, connection),
         :ok <-
           Policy.authorize(
             policy(opts),
             operation,
             input,
             context,
             connection,
             policy_context(opts)
           ),
         effective_scopes = CredentialLease.effective_scopes(lease, connection),
         {:ok, required_scopes} <-
           ScopeRequirements.required_scopes(operation, input, connection, effective_scopes),
         :ok <- require_scopes(connection, effective_scopes, required_scopes) do
      :ok
    end
  end

  @doc """
  Evaluates connection-only availability for an operation.

  This is useful before a credential lease exists, for example when rendering a
  host UI or generated Jido plugin tool list. Lease expiration and lease scope
  reduction are intentionally not checked here.
  """
  @spec connection_availability(operation(), Connection.t(), map(), keyword() | map()) ::
          {:available, [String.t()]}
          | {:missing_scopes, [String.t()]}
          | :connection_required
          | :disabled_by_policy
          | {:configuration_error, Error.error()}
  def connection_availability(operation, %Connection{} = connection, input \\ %{}, opts \\ [])
      when is_map(input) do
    with :ok <- require_connected(connection, operation),
         :ok <- require_supported_profile(operation, connection),
         :ok <-
           Policy.authorize(
             policy(opts),
             operation,
             input,
             context(opts),
             connection,
             policy_context(opts)
           ),
         {:ok, required_scopes} <- required_scopes(operation, input, connection) do
      missing_scopes = required_scopes -- connection.scopes

      if missing_scopes == [] do
        {:available, required_scopes}
      else
        {:missing_scopes, missing_scopes}
      end
    else
      {:error, %Error.AuthError{reason: :policy_denied}} -> :disabled_by_policy
      {:error, %Error.AuthError{}} -> :connection_required
      {:error, %_{} = error} -> {:configuration_error, error}
      _other -> :connection_required
    end
  end

  @doc "Returns all auth profiles accepted by an action, trigger, or projection."
  @spec operation_auth_profiles(operation()) :: [atom()]
  def operation_auth_profiles(operation) do
    case Map.get(operation, :auth_profiles, []) do
      [] -> [Map.fetch!(operation, :auth_profile)]
      profiles -> profiles
    end
  end

  @doc "Returns a stable action/trigger id for error details and host UIs."
  @spec operation_id(operation()) :: String.t() | nil
  def operation_id(%{action_id: action_id}), do: action_id
  def operation_id(%{trigger_id: trigger_id}), do: trigger_id
  def operation_id(%{id: id}), do: id
  def operation_id(_operation), do: nil

  @doc "Resolves static or provider-specific scopes for an operation."
  @spec required_scopes(operation(), map(), Connection.t() | nil) ::
          {:ok, [String.t()]} | {:error, Error.error()}
  def required_scopes(operation, input, connection) do
    ScopeRequirements.required_scopes(operation, input, connection)
  end

  defp fetch_connection(%Context{connection: %Connection{} = connection}, _operation) do
    {:ok, connection}
  end

  defp fetch_connection(%Context{}, operation) do
    {:error, Error.connection_required(%{operation_id: operation_id(operation)})}
  end

  defp require_connected(%Connection{status: :connected}, _operation), do: :ok

  defp require_connected(%Connection{} = connection, operation) do
    {:error,
     Error.connection_required(%{
       operation_id: operation_id(operation),
       connection_id: connection.id,
       status: connection.status
     })}
  end

  defp require_lease_connection(%Connection{} = connection, %CredentialLease{} = lease) do
    if connection.id == lease.connection_id do
      :ok
    else
      {:error, Error.credential_connection_mismatch(connection.id, lease.connection_id)}
    end
  end

  defp require_supported_profile(operation, %Connection{} = connection) do
    allowed_profiles = operation_auth_profiles(operation)

    if connection.profile in allowed_profiles do
      :ok
    else
      {:error,
       Error.unsupported_auth_profile(connection.id, connection.profile, allowed_profiles)}
    end
  end

  defp require_scopes(%Connection{} = connection, effective_scopes, required_scopes) do
    missing_scopes = required_scopes -- effective_scopes

    if missing_scopes == [] do
      :ok
    else
      {:error, Error.missing_scopes(connection.id, missing_scopes)}
    end
  end

  defp policy(opts), do: get_option(opts, :policy)

  defp policy_context(opts) do
    get_option(opts, :policy_context) || %{}
  end

  defp context(opts) do
    case get_option(opts, :context) || get_option(opts, :integration_context) do
      %Context{} = context -> context
      attrs when is_map(attrs) -> attrs |> Context.new() |> elem_or_nil()
      _other -> nil
    end
  end

  defp get_option(opts, key) when is_list(opts), do: Keyword.get(opts, key)
  defp get_option(opts, key) when is_map(opts), do: Map.get(opts, key)

  defp elem_or_nil({:ok, value}), do: value
  defp elem_or_nil(_other), do: nil
end
