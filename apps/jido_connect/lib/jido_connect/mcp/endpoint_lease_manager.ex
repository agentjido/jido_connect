defmodule Jido.Connect.MCP.EndpointLeaseManager do
  @moduledoc """
  Owns the lifetime of host-authenticated MCP endpoints.

  The manager stores endpoint ownership evidence and an opaque client
  reference. It does not store endpoint definitions or credential material.
  """

  use GenServer

  alias Jido.Connect.{Connection, CredentialLease, Data, Error}
  alias Jido.Connect.MCP.{ClientSource, HostEndpoint}

  @name __MODULE__
  @default_drain_timeout_ms 5_000

  @type connection_key :: {String.t(), String.t()}
  @type connection_ref :: Connection.t() | connection_key()

  @type token :: %{
          required(:tenant_id) => String.t(),
          required(:connection_id) => String.t(),
          required(:endpoint_id) => String.t(),
          required(:generation) => pos_integer(),
          required(:endpoint_fingerprint) => String.t(),
          required(:connection_revision) => non_neg_integer(),
          required(:credential_version) => non_neg_integer(),
          required(:expires_at) => DateTime.t(),
          required(:client_module) => module(),
          required(:client_ref) => term()
        }

  @doc "Starts the lease manager. Accepts `:name` and `:drain_timeout_ms`."
  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: Keyword.get(opts, :name, @name))
  end

  @doc false
  @spec acquire(Connection.t(), CredentialLease.t(), ClientSource.t()) ::
          {:ok, token()} | {:error, Error.error()}
  def acquire(%Connection{} = connection, %CredentialLease{} = lease, %ClientSource{} = source) do
    call({:acquire, connection, lease, source}, :infinity)
  end

  @doc "Releases one active use of the endpoint generation named by the token."
  @spec release(token()) :: :ok
  def release(token) when is_map(token), do: call({:release, token})

  @doc """
  Retires the current endpoint and sets the minimum durable ownership versions
  that a replacement endpoint can use.

  The fence is monotonic. A caller cannot lower either version or clear a
  revocation tombstone without advancing at least one version.
  """
  @spec fence(connection_ref(), keyword()) :: :ok | {:error, Error.error()}
  def fence(connection, opts) when is_list(opts) do
    with {:ok, key} <- connection_key(connection),
         {:ok, connection_revision} <- fence_version(opts, :connection_revision),
         {:ok, credential_version} <- fence_version(opts, :credential_version) do
      call({:fence, key, connection_revision, credential_version})
    end
  end

  @doc "Returns `:ok` while the token's endpoint generation is current, active, and unexpired."
  @spec ensure_dispatchable(token()) :: :ok | {:error, Error.error()}
  def ensure_dispatchable(token) when is_map(token),
    do: call({:ensure_dispatchable, token})

  @doc false
  @spec bind_schema(token(), String.t(), String.t()) :: :ok | {:error, Error.error()}
  def bind_schema(token, tool_name, schema_hash)
      when is_map(token) and is_binary(tool_name) and is_binary(schema_hash) do
    call({:bind_schema, token, tool_name, schema_hash})
  end

  @doc """
  Runs one operation after the final generation fence.

  The operation is never retried. Its `revoked?` result lets write callers
  classify a failed send as uncertain instead of moving it to a new endpoint.
  """
  @spec dispatch(token(), (-> result)) ::
          {:ok, result, boolean()} | {:error, Error.error()}
        when result: term()
  def dispatch(token, fun) when is_map(token) and is_function(fun, 0) do
    with :ok <- call({:begin_dispatch, token}) do
      try do
        result = fun.()
        {:ok, result, call({:finish_dispatch, token})}
      rescue
        exception ->
          _ = call({:finish_dispatch, token})
          reraise exception, __STACKTRACE__
      catch
        kind, reason ->
          _ = call({:finish_dispatch, token})
          :erlang.raise(kind, reason, __STACKTRACE__)
      end
    end
  end

  @doc "Retires every endpoint for the connection and blocks reuse of its current ownership."
  @spec revoke(connection_ref()) :: :ok | {:error, Error.error()}
  def revoke(connection) do
    with {:ok, key} <- connection_key(connection), do: call({:revoke, key})
  end

  @doc "Revokes the connection's endpoints after the host removes the connection."
  @spec connection_removed(connection_ref()) :: :ok | {:error, Error.error()}
  def connection_removed(connection), do: revoke(connection)

  @doc "Retires every endpoint for the connection as expired."
  @spec expire(connection_ref()) :: :ok | {:error, Error.error()}
  def expire(connection) do
    with {:ok, key} <- connection_key(connection), do: call({:expire, key})
  end

  @doc "Stops every endpoint client for the connection without waiting for active calls to drain."
  @spec force_stop(connection_ref()) :: :ok | {:error, Error.error()}
  def force_stop(connection) do
    with {:ok, key} <- connection_key(connection), do: call({:force_stop, key})
  end

  @doc "Returns public ownership records for the connection's endpoint generations, oldest first."
  @spec ownership(connection_ref()) :: [map()] | {:error, Error.error()}
  def ownership(connection) do
    with {:ok, key} <- connection_key(connection), do: call({:ownership, key})
  end

  @impl true
  def init(opts) do
    {:ok,
     %{
       records: %{},
       current: %{},
       generations: %{},
       ownership_barriers: %{},
       pending: %{},
       drain_timeout_ms: Keyword.get(opts, :drain_timeout_ms, @default_drain_timeout_ms)
     }}
  end

  @impl true
  def handle_call({:acquire, connection, lease, source}, from, state) do
    with :ok <- CredentialLease.require_unexpired(lease),
         :ok <- CredentialLease.validate_connection_binding(lease, connection),
         {:ok, ownership} <- ownership_for(connection, lease, source) do
      reply_to_acquire(ownership, source, lease, from, state)
    else
      {:error, error} -> {:reply, {:error, error}, state}
    end
  end

  def handle_call({:start_finished, start_ref, result}, _from, state) do
    case Map.pop(state.pending, start_ref) do
      {nil, _pending} ->
        {:reply, :rejected, state}

      {pending, remaining} ->
        Process.demonitor(pending.monitor, [:flush])
        state = %{state | pending: remaining}
        {reply, acknowledgment, state} = finish_pending_start(result, pending, state)
        GenServer.reply(pending.from, reply)
        {:reply, acknowledgment, state}
    end
  end

  def handle_call({:release, token}, _from, state) do
    {:reply, :ok, update_record(token, state, &decrement_active/1)}
  end

  def handle_call({:ensure_dispatchable, token}, _from, state) do
    {:reply, dispatchable?(token, state), state}
  end

  def handle_call({:bind_schema, token, tool_name, schema_hash}, _from, state) do
    case bind_record_schema(token, tool_name, schema_hash, state) do
      {:ok, state} -> {:reply, :ok, state}
      {:error, error} -> {:reply, {:error, error}, state}
    end
  end

  def handle_call({:begin_dispatch, token}, _from, state) do
    case dispatchable?(token, state) do
      :ok -> {:reply, :ok, update_record(token, state, &increment_active/1)}
      error -> {:reply, error, state}
    end
  end

  def handle_call({:finish_dispatch, token}, _from, state) do
    {revoked?, state} = finish_dispatch(token, state)
    {:reply, revoked?, state}
  end

  def handle_call({:revoke, key}, _from, state) do
    state = state |> cancel_pending(key) |> then(&tombstone_ownership(key, &1))
    {:reply, :ok, retire_connection(key, state, :revoked)}
  end

  def handle_call(
        {:fence, key, connection_revision, credential_version},
        _from,
        state
      ) do
    case advance_fence(key, connection_revision, credential_version, state) do
      {:ok, state} ->
        state = cancel_pending(state, key)
        {:reply, :ok, retire_connection(key, state, :revoked)}

      {:error, error} ->
        {:reply, {:error, error}, state}
    end
  end

  def handle_call({:expire, key}, _from, state) do
    state = cancel_pending(state, key)
    {:reply, :ok, retire_connection(key, state, :expired)}
  end

  def handle_call({:force_stop, key}, _from, state) do
    state =
      state.records
      |> Map.values()
      |> Enum.filter(&(record_connection_key(&1) == key))
      |> Enum.reduce(cancel_pending(state, key), fn record, acc ->
        remove_record(record, acc)
      end)

    {:reply, :ok, %{state | current: Map.delete(state.current, key)}}
  end

  def handle_call({:ownership, key}, _from, state) do
    records =
      state.records
      |> Map.values()
      |> Enum.filter(&(record_connection_key(&1) == key))
      |> Enum.map(&public_record/1)
      |> Enum.sort_by(& &1.generation)

    {:reply, records, state}
  end

  @impl true
  def handle_info({:DOWN, monitor, :process, _pid, reason}, state) do
    case Enum.find(state.pending, fn {_start_ref, pending} -> pending.monitor == monitor end) do
      {start_ref, pending} ->
        GenServer.reply(pending.from, {:error, client_start_error(reason)})
        {:noreply, %{state | pending: Map.delete(state.pending, start_ref)}}

      nil ->
        {:noreply, state}
    end
  end

  def handle_info({:force_stop, key}, state) do
    case Map.fetch(state.records, key) do
      {:ok, record} -> {:noreply, remove_record(record, state)}
      :error -> {:noreply, state}
    end
  end

  def handle_info({:expire, key, expiry_token}, state) do
    case Map.fetch(state.records, key) do
      {:ok, %{expiry_token: ^expiry_token} = record} ->
        if DateTime.compare(record.expires_at, DateTime.utc_now()) == :gt do
          record = schedule_expiry(record)
          {:noreply, put_in(state.records[key], record)}
        else
          {:noreply, retire_record(record, state, :expired)}
        end

      _stale_or_missing ->
        {:noreply, state}
    end
  end

  defp reply_to_acquire(ownership, source, lease, from, state) do
    case acquire_record(ownership, state) do
      {:ok, record, next_state} ->
        {:reply, {:ok, token(record, lease.expires_at)}, next_state}

      {:start, next_state} ->
        start_pending(source, ownership, lease.expires_at, from, next_state)

      {:error, error, next_state} ->
        {:reply, {:error, error}, next_state}
    end
  end

  defp acquire_record(ownership, state) do
    case validate_ownership_barrier(ownership, state) do
      :ok -> acquire_current_record(ownership, state)
      {:error, error} -> {:error, error, state}
    end
  end

  defp acquire_current_record(ownership, state) do
    current_key = Map.get(state.current, record_connection_key(ownership))

    case Map.get(state.records, current_key) do
      record when is_map(record) -> reuse_record(record, ownership, state)
      nil -> {:start, state}
    end
  end

  defp reuse_record(record, ownership, state) do
    if same_ownership?(record, ownership) do
      record =
        record
        |> refresh_expiry(ownership.expires_at)
        |> increment_active()
        |> schedule_expiry()

      {:ok, record, put_in(state.records[record.key], record)}
    else
      {:start, state}
    end
  end

  defp start_pending(source, ownership, lease_expires_at, from, state) do
    manager = self()
    start_ref = make_ref()

    {_pid, monitor} =
      spawn_monitor(fn ->
        result = ClientSource.start(source)

        accepted? =
          try do
            GenServer.call(manager, {:start_finished, start_ref, result}, :infinity) == :accepted
          catch
            :exit, _reason -> false
          end

        unless accepted?, do: stop_started_client(result)
      end)

    pending = %{
      from: from,
      ownership: ownership,
      lease_expires_at: lease_expires_at,
      cancelled?: false,
      monitor: monitor
    }

    {:noreply, put_in(state.pending[start_ref], pending)}
  end

  defp finish_pending_start({:ok, client_module, client_ref, owned_client?}, pending, state) do
    ownership = pending.ownership

    with true <- not pending.cancelled?,
         :ok <- require_unexpired(pending.lease_expires_at),
         :ok <- validate_ownership_barrier(ownership, state) do
      case acquire_record(ownership, state) do
        {:ok, record, state} ->
          {{:ok, token(record, pending.lease_expires_at)}, :unused, state}

        {:start, state} ->
          {record, state} =
            register_started_generation(
              ownership,
              client_module,
              client_ref,
              owned_client?,
              state
            )

          {{:ok, token(record, pending.lease_expires_at)}, :accepted, state}

        {:error, error, state} ->
          {{:error, error}, :rejected, state}
      end
    else
      false -> {{:error, stale_fence_error()}, :rejected, state}
      {:error, error} -> {{:error, error}, :rejected, state}
    end
  end

  defp finish_pending_start({:error, reason}, _pending, state),
    do: {{:error, client_start_error(reason)}, :rejected, state}

  defp finish_pending_start(_result, _pending, state),
    do: {{:error, client_start_error(:invalid_result)}, :rejected, state}

  defp stop_started_client({:ok, module, ref, owned_client?}),
    do: ClientSource.stop(module, ref, owned_client?)

  defp stop_started_client(_result), do: :ok

  defp register_started_generation(ownership, client_module, client_ref, owned_client?, state) do
    connection_key = record_connection_key(ownership)
    old_record = Map.get(state.records, Map.get(state.current, connection_key))
    generation = next_generation(connection_key, state)
    endpoint_id = generation_endpoint_id(ownership.base_endpoint_id, generation)

    record =
      Map.merge(ownership, %{
        key: {ownership.tenant_id, ownership.connection_id, generation},
        generation: generation,
        endpoint_id: endpoint_id,
        client_module: client_module,
        client_ref: client_ref,
        owned_client?: owned_client?,
        active: 1,
        schema_hashes: %{},
        status: :active
      })

    record = schedule_expiry(record)
    state = put_in(state.records[record.key], record)
    state = put_in(state.current[connection_key], record.key)
    state = put_in(state.generations[connection_key], generation)
    state = accept_ownership(ownership, state)
    state = if old_record, do: retire_record(old_record, state, :draining), else: state
    {record, state}
  end

  defp retire_connection(connection_key, state, status) do
    state = %{state | current: Map.delete(state.current, connection_key)}

    state.records
    |> Map.values()
    |> Enum.filter(&(record_connection_key(&1) == connection_key))
    |> Enum.reduce(state, fn record, acc -> retire_record(record, acc, status) end)
  end

  defp retire_record(record, state, status) do
    record = %{record | status: status}
    state = put_in(state.records[record.key], record)

    if record.active == 0 do
      remove_record(record, state)
    else
      Process.send_after(self(), {:force_stop, record.key}, state.drain_timeout_ms)
      state
    end
  end

  defp update_record(token, state, fun) do
    case Map.fetch(state.records, record_key(token)) do
      {:ok, record} ->
        record = fun.(record)
        state = put_in(state.records[record.key], record)

        if record.active == 0 and record.status != :active,
          do: remove_record(record, state),
          else: state

      :error ->
        state
    end
  end

  defp finish_dispatch(token, state) do
    {dispatchable?(token, state) != :ok, update_record(token, state, &decrement_active/1)}
  end

  defp bind_record_schema(token, tool_name, schema_hash, state) do
    with :ok <- dispatchable?(token, state),
         {:ok, record} <- Map.fetch(state.records, record_key(token)) do
      case Map.fetch(record.schema_hashes, tool_name) do
        :error ->
          record = put_in(record.schema_hashes[tool_name], schema_hash)
          {:ok, put_in(state.records[record.key], record)}

        {:ok, ^schema_hash} ->
          {:ok, state}

        {:ok, expected_hash} ->
          {:error,
           Error.validation("MCP tool schema changed before execution",
             reason: :mcp_tool_schema_changed,
             subject: tool_name,
             details: %{
               expected_schema_hash: expected_hash,
               actual_schema_hash: schema_hash
             }
           )}
      end
    else
      {:error, %_{} = error} ->
        {:error, error}

      :error ->
        {:error,
         Error.auth("MCP endpoint lease is no longer active", reason: :mcp_endpoint_lease_revoked)}
    end
  end

  defp remove_record(record, state) do
    :ok = ClientSource.stop(record.client_module, record.client_ref, record.owned_client?)
    state = %{state | records: Map.delete(state.records, record.key)}

    if Map.get(state.current, record_connection_key(record)) == record.key do
      %{state | current: Map.delete(state.current, record_connection_key(record))}
    else
      state
    end
  end

  defp dispatchable?(token, state) do
    with {:ok, record} <- Map.fetch(state.records, record_key(token)),
         true <- record.status == :active,
         true <- Map.get(state.current, record_connection_key(record)) == record.key,
         true <- unexpired?(Map.get(token, :expires_at)),
         true <- DateTime.compare(record.expires_at, DateTime.utc_now()) == :gt do
      :ok
    else
      _ ->
        {:error,
         Error.auth("MCP endpoint lease is no longer active", reason: :mcp_endpoint_lease_revoked)}
    end
  end

  defp ownership_for(connection, lease, source) do
    with {:ok, connection_revision} <- connection_revision(connection),
         {:ok, credential_version} <- credential_version(lease) do
      {:ok,
       %{
         tenant_id: connection.tenant_id,
         connection_id: connection.id,
         base_endpoint_id: HostEndpoint.internal_id(connection),
         endpoint_fingerprint: ClientSource.fingerprint(source),
         connection_revision: connection_revision,
         credential_version: credential_version,
         source_module: source.module,
         source_ref: source.ref,
         expires_at: lease.expires_at
       }}
    end
  end

  defp connection_revision(connection) do
    required_version(
      connection.metadata,
      :connection_revision,
      :revision,
      "MCP connection revision is required",
      :mcp_connection_revision_required,
      connection.id
    )
  end

  defp credential_version(lease) do
    required_version(
      lease.metadata,
      :credential_version,
      :version,
      "MCP credential version is required",
      :mcp_credential_version_required,
      lease.connection_id
    )
  end

  defp required_version(metadata, primary_key, fallback_key, message, reason, connection_id) do
    case Data.get(metadata, primary_key, Data.get(metadata, fallback_key, :missing)) do
      version when is_integer(version) and version >= 0 -> {:ok, version}
      _other -> {:error, Error.auth(message, reason: reason, connection_id: connection_id)}
    end
  end

  defp next_generation(connection_key, state) do
    Map.get(state.generations, connection_key, 0) + 1
  end

  defp generation_endpoint_id(base_id, 1), do: base_id
  defp generation_endpoint_id(base_id, generation), do: "#{base_id}:g#{generation}"

  defp same_ownership?(record, ownership) do
    record.status == :active and
      Enum.all?(
        [
          :tenant_id,
          :connection_id,
          :endpoint_fingerprint,
          :connection_revision,
          :credential_version,
          :source_module,
          :source_ref
        ],
        fn key ->
          Map.fetch!(record, key) == Map.fetch!(ownership, key)
        end
      )
  end

  defp validate_ownership_barrier(ownership, state) do
    case Map.get(state.ownership_barriers, record_connection_key(ownership)) do
      nil ->
        :ok

      barrier ->
        check_ownership_barrier(ownership, barrier)
    end
  end

  defp check_ownership_barrier(ownership, barrier) do
    cond do
      ownership.connection_revision < barrier.connection_revision -> stale_ownership()
      ownership.credential_version < barrier.credential_version -> stale_ownership()
      newer_ownership?(ownership, barrier) -> :ok
      barrier.tombstone? -> stale_ownership()
      is_nil(barrier.endpoint_fingerprint) -> :ok
      ownership.endpoint_fingerprint == barrier.endpoint_fingerprint -> :ok
      true -> stale_ownership()
    end
  end

  defp accept_ownership(ownership, state) do
    barrier = %{
      connection_revision: ownership.connection_revision,
      credential_version: ownership.credential_version,
      endpoint_fingerprint: ownership.endpoint_fingerprint,
      tombstone?: false
    }

    put_in(state.ownership_barriers[record_connection_key(ownership)], barrier)
  end

  defp advance_fence(connection_key, connection_revision, credential_version, state) do
    case Map.get(state.ownership_barriers, connection_key) do
      nil ->
        {:ok,
         put_ownership_barrier(state, connection_key, connection_revision, credential_version)}

      barrier ->
        target = %{
          connection_revision: connection_revision,
          credential_version: credential_version
        }

        cond do
          connection_revision < barrier.connection_revision ->
            {:error, stale_fence_error()}

          credential_version < barrier.credential_version ->
            {:error, stale_fence_error()}

          pending_fence?(target, barrier) ->
            {:ok, state}

          not newer_ownership?(target, barrier) ->
            {:error, stale_fence_error()}

          true ->
            {:ok,
             put_ownership_barrier(state, connection_key, connection_revision, credential_version)}
        end
    end
  end

  defp put_ownership_barrier(state, connection_key, connection_revision, credential_version) do
    barrier = %{
      connection_revision: connection_revision,
      credential_version: credential_version,
      endpoint_fingerprint: nil,
      tombstone?: false
    }

    put_in(state.ownership_barriers[connection_key], barrier)
  end

  defp tombstone_ownership(connection_key, state) do
    Map.update(
      state,
      :ownership_barriers,
      %{},
      &Map.update(&1, connection_key, empty_tombstone(), fn barrier ->
        %{barrier | tombstone?: true}
      end)
    )
  end

  defp empty_tombstone do
    %{
      connection_revision: 0,
      credential_version: 0,
      endpoint_fingerprint: nil,
      tombstone?: true
    }
  end

  defp newer_ownership?(ownership, barrier) do
    ownership.connection_revision > barrier.connection_revision or
      ownership.credential_version > barrier.credential_version
  end

  defp pending_fence?(ownership, barrier) do
    ownership.connection_revision == barrier.connection_revision and
      ownership.credential_version == barrier.credential_version and
      is_nil(barrier.endpoint_fingerprint) and not barrier.tombstone?
  end

  defp stale_ownership, do: {:error, stale_fence_error()}

  defp stale_fence_error do
    Error.auth("MCP endpoint ownership is stale", reason: :mcp_endpoint_lease_stale)
  end

  defp fence_version(opts, key) do
    case Keyword.get(opts, key) do
      version when is_integer(version) and version >= 0 -> {:ok, version}
      _other -> {:error, stale_fence_error()}
    end
  end

  defp token(record, lease_expires_at) do
    record
    |> Map.take([
      :tenant_id,
      :connection_id,
      :endpoint_id,
      :generation,
      :endpoint_fingerprint,
      :connection_revision,
      :credential_version,
      :client_module,
      :client_ref
    ])
    |> Map.put(:expires_at, lease_expires_at)
  end

  defp unexpired?(%DateTime{} = expires_at),
    do: DateTime.compare(expires_at, DateTime.utc_now()) == :gt

  defp unexpired?(_expires_at), do: false

  defp record_key(token),
    do: {Map.get(token, :tenant_id), Map.get(token, :connection_id), Map.get(token, :generation)}

  defp record_connection_key(record), do: {record.tenant_id, record.connection_id}

  defp connection_key(%Connection{tenant_id: tenant_id, id: connection_id}),
    do: connection_key({tenant_id, connection_id})

  defp connection_key({tenant_id, connection_id})
       when is_binary(tenant_id) and tenant_id != "" and is_binary(connection_id) and
              connection_id != "",
       do: {:ok, {tenant_id, connection_id}}

  defp connection_key(_connection) do
    {:error,
     Error.validation("MCP connection identity requires tenant and connection ids",
       reason: :invalid_mcp_connection_key
     )}
  end

  defp increment_active(record), do: %{record | active: record.active + 1}
  defp decrement_active(record), do: %{record | active: max(record.active - 1, 0)}

  defp refresh_expiry(record, expires_at) do
    if DateTime.compare(expires_at, record.expires_at) == :gt,
      do: %{record | expires_at: expires_at},
      else: record
  end

  defp public_record(record) do
    record
    |> Map.take([
      :tenant_id,
      :connection_id,
      :endpoint_id,
      :generation,
      :endpoint_fingerprint,
      :connection_revision,
      :credential_version,
      :expires_at,
      :active,
      :status
    ])
  end

  defp start_reason(reason) when is_atom(reason), do: reason
  defp start_reason({reason, _details}) when is_atom(reason), do: reason
  defp start_reason({reason, _detail, _backend}) when is_atom(reason), do: reason
  defp start_reason(_reason), do: :client_start_failed

  defp client_start_error(reason) do
    Error.execution("MCP client start failed",
      phase: :client_start,
      details: %{reason: start_reason(reason)}
    )
  end

  defp require_unexpired(expires_at) do
    if unexpired?(expires_at),
      do: :ok,
      else: {:error, Error.credential_lease_expired(expires_at)}
  end

  defp cancel_pending(state, key) do
    pending =
      Map.new(state.pending, fn {start_ref, attempt} ->
        attempt =
          if record_connection_key(attempt.ownership) == key,
            do: %{attempt | cancelled?: true},
            else: attempt

        {start_ref, attempt}
      end)

    %{state | pending: pending}
  end

  defp schedule_expiry(record) do
    timeout = max(DateTime.diff(record.expires_at, DateTime.utc_now(), :millisecond), 1)
    expiry_token = make_ref()
    Process.send_after(self(), {:expire, record.key, expiry_token}, timeout)
    Map.put(record, :expiry_token, expiry_token)
  end

  defp call(message, timeout \\ 5_000) do
    ensure_started()
    GenServer.call(@name, message, timeout)
  end

  defp ensure_started do
    if is_nil(Process.whereis(@name)) do
      {:ok, _apps} = Application.ensure_all_started(:jido_connect)
    end

    :ok
  end
end
