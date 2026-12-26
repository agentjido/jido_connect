defmodule Jido.Connect.Runtime do
  @moduledoc false

  @max_request_timeout_ms 120_000

  alias Jido.Connect.{
    ActionSpec,
    Authorization,
    Callback,
    Context,
    CredentialLease,
    Error,
    ExecutionAuthorization,
    ExecutionSnapshot,
    Field,
    PreparedAction,
    Sanitizer,
    Spec,
    Telemetry,
    TriggerSpec
  }

  @doc false
  @spec invoke(Spec.t(), String.t(), map(), Jido.Connect.runtime_opts()) ::
          {:ok, map()} | {:error, Error.error()}
  def invoke(%Spec{} = integration, action_id, input, opts) do
    Telemetry.span_with_stop_metadata(
      :invoke,
      telemetry_metadata(integration, action_id, opts),
      fn -> integration |> do_invoke(action_id, input, opts) |> with_lease_metadata() end
    )
  end

  @doc false
  @spec prepare(Spec.t(), String.t(), map(), Jido.Connect.runtime_opts()) ::
          {:ok, PreparedAction.t()} | {:error, Error.error()}
  def prepare(%Spec{} = integration, action_id, input, opts) do
    Telemetry.span_with_stop_metadata(
      :prepare,
      telemetry_metadata(integration, action_id, opts),
      fn -> integration |> do_prepare(action_id, input, opts) |> with_lease_metadata() end
    )
  end

  @doc false
  @spec commit(Spec.t(), PreparedAction.t(), map(), Jido.Connect.runtime_opts()) ::
          {:ok, map()} | {:error, Error.error()}
  def commit(%Spec{} = integration, %PreparedAction{} = prepared, input, opts) do
    Telemetry.span_with_stop_metadata(
      :commit,
      telemetry_metadata(integration, prepared.action_id, opts),
      fn -> integration |> do_commit(prepared, input, opts) |> with_lease_metadata() end
    )
  end

  @doc false
  @spec poll(Spec.t(), String.t(), map(), Jido.Connect.runtime_opts()) ::
          {:ok, %{signals: [map()], checkpoint: term()}} | {:error, Error.error()}
  def poll(%Spec{} = integration, trigger_id, config, opts) do
    Telemetry.span_with_stop_metadata(
      :poll,
      telemetry_metadata(integration, trigger_id, opts),
      fn -> integration |> do_poll(trigger_id, config, opts) |> with_lease_metadata() end
    )
  end

  # Each do_* returns `{result, lease}` once a lease is resolved, or a bare
  # error before that, so stop telemetry can report the resolved lease owner.
  defp with_lease_metadata({result, %CredentialLease{connection_id: connection_id}}),
    do: {result, %{credential_lease_connection_id: connection_id}}

  defp with_lease_metadata(result), do: {result, %{}}

  defp do_invoke(%Spec{} = integration, action_id, input, opts) do
    with {:ok, action} <- find_action(integration, action_id),
         {:ok, parsed_input} <- parse_schema(action.input_schema, input, :input),
         {:ok, context} <- fetch_context(opts),
         {:ok, request_timeout_ms} <- request_timeout_ms(opts),
         :ok <- ExecutionAuthorization.require_direct_allowed(action, context, opts),
         {:ok, lease} <- fetch_execution_lease(opts, action, parsed_input, context) do
      result =
        with :ok <- CredentialLease.require_unexpired(lease),
             {:ok, output} <-
               run_action_handler(
                 action,
                 parsed_input,
                 handler_context(integration, action, context, lease, opts, request_timeout_ms)
               ) do
          parse_output_schema(action, output)
        end

      {result, lease}
    end
  end

  defp do_prepare(%Spec{} = integration, action_id, input, opts) do
    with {:ok, action} <- find_action(integration, action_id),
         {:ok, parsed_input} <- parse_schema(action.input_schema, input, :input),
         {:ok, context} <- fetch_context(opts),
         {:ok, lease} <- fetch_execution_lease(opts, action, parsed_input, context) do
      result =
        with {:ok, ttl_ms} <- prepare_ttl_ms(opts),
             {:ok, preview} <-
               ExecutionSnapshot.preview(action, parsed_input, context.connection),
             {:ok, current} <- snapshot(integration, action, parsed_input, context, lease, opts) do
          now = get_option(opts, :now) || DateTime.utc_now()
          expires_at = earliest_expiry(DateTime.add(now, ttl_ms, :millisecond), lease.expires_at)

          fields =
            current
            |> Map.new()
            |> Map.merge(%{
              id: prepared_id(),
              preview: preview,
              prepared_at: now,
              expires_at: expires_at
            })

          {:ok, struct!(PreparedAction, fields)}
        end

      {result, lease}
    end
  end

  defp do_commit(%Spec{} = integration, %PreparedAction{} = prepared, input, opts) do
    started_at = System.monotonic_time()
    now = get_option(opts, :now)

    with :ok <- require_unexpired_prepared(prepared, opts),
         {:ok, action} <- find_action(integration, prepared.action_id),
         {:ok, parsed_input} <- parse_schema(action.input_schema, input, :input),
         {:ok, context} <- fetch_context(opts),
         {:ok, request_timeout_ms} <- request_timeout_ms(opts),
         {:ok, lease} <-
           fetch_execution_lease(
             opts,
             action,
             parsed_input,
             context,
             commit_auth_opts(opts, now, started_at)
           ) do
      result =
        with {:ok, current} <- snapshot(integration, action, parsed_input, context, lease, opts),
             :ok <- require_matching_snapshot(current, prepared, context),
             :ok <- ExecutionAuthorization.validate(prepared, action, context, opts),
             :ok <- require_unexpired_prepared(prepared, now: commit_now(now, started_at)),
             :ok <- CredentialLease.require_unexpired(lease, commit_now(now, started_at)),
             {:ok, output} <-
               run_action_handler(
                 action,
                 parsed_input,
                 integration
                 |> handler_context(action, context, lease, opts, request_timeout_ms)
                 |> Map.put(:execution, %{
                   id: prepared.execution_id,
                   prepared_action_id: prepared.id,
                   idempotency_key: prepared.idempotency_key
                 })
               ) do
          parse_output_schema(action, output)
        end

      {result, lease}
    end
  end

  defp handler_context(integration, action, context, lease, opts, request_timeout_ms) do
    %{
      integration: integration,
      action: action,
      context: context,
      credential_lease: lease,
      credentials: lease.fields,
      provider_client: get_option(opts, :provider_client),
      request_timeout_ms: request_timeout_ms
    }
  end

  # Commit checks every expiry against one clock: the `:now` option advanced by
  # the time commit has spent, or the wall clock when `:now` is absent.
  defp commit_now(nil, _started_at), do: DateTime.utc_now()
  defp commit_now(now, started_at), do: elapsed_now(now, started_at)

  defp commit_auth_opts(opts, nil, _started_at), do: auth_opts(opts)

  defp commit_auth_opts(opts, now, started_at),
    do: Map.put(auth_opts(opts), :now, elapsed_now(now, started_at))

  defp elapsed_now(now, started_at) do
    elapsed_us =
      System.monotonic_time()
      |> Kernel.-(started_at)
      |> System.convert_time_unit(:native, :microsecond)

    DateTime.add(now, elapsed_us, :microsecond)
  end

  defp do_poll(%Spec{} = integration, trigger_id, config, opts) do
    with {:ok, trigger} <- find_trigger(integration, trigger_id),
         {:ok, parsed_config} <- parse_schema(trigger.config_schema, config, :config),
         {:ok, context} <- fetch_context(opts),
         {:ok, request_timeout_ms} <- request_timeout_ms(opts),
         {:ok, lease} <- fetch_execution_lease(opts, trigger, parsed_config, context) do
      result =
        with :ok <- CredentialLease.require_unexpired(lease),
             {:ok, result} <-
               run_poll_handler(trigger, parsed_config, %{
                 integration: integration,
                 trigger: trigger,
                 context: context,
                 credential_lease: lease,
                 credentials: lease.fields,
                 checkpoint: get_option(opts, :checkpoint),
                 provider_client: get_option(opts, :provider_client),
                 request_timeout_ms: request_timeout_ms
               }),
             {:ok, result} <- validate_poll_envelope(trigger, result),
             {:ok, signals} <- validate_signals(trigger, Map.get(result, :signals, [])) do
          {:ok, %{signals: signals, checkpoint: Map.get(result, :checkpoint)}}
        end

      {result, lease}
    end
  end

  defp validate_poll_envelope(_trigger, result) when is_map(result), do: {:ok, result}

  defp validate_poll_envelope(trigger, result) do
    {:error,
     Error.execution("Provider poll handler returned an invalid result",
       phase: :handler,
       details: %{
         operation_id: trigger.id,
         expected: :map,
         returned: Sanitizer.sanitize(result, :transport)
       }
     )}
  end

  @doc false
  @spec find_action(Spec.t(), String.t()) :: {:ok, ActionSpec.t()} | {:error, Error.error()}
  def find_action(%Spec{} = integration, action_id) do
    case Enum.find(integration.actions, &(&1.id == action_id)) do
      %ActionSpec{} = action -> {:ok, action}
      nil -> {:error, Error.unknown_action(action_id)}
    end
  end

  @doc false
  @spec find_trigger(Spec.t(), String.t()) :: {:ok, TriggerSpec.t()} | {:error, Error.error()}
  def find_trigger(%Spec{} = integration, trigger_id) do
    case Enum.find(integration.triggers, &(&1.id == trigger_id)) do
      %TriggerSpec{} = trigger -> {:ok, trigger}
      nil -> {:error, Error.unknown_trigger(trigger_id)}
    end
  end

  defp fetch_context(opts) do
    case fetch_option(opts, :context) do
      {:ok, %Context{} = context} ->
        {:ok, context}

      {:ok, attrs} when is_map(attrs) ->
        attrs |> Context.new() |> normalize_schema_result(:context)

      _missing_or_invalid ->
        {:error, Error.context_required()}
    end
  end

  defp fetch_credential_lease(opts) do
    case fetch_option(opts, :credential_lease) do
      {:ok, %CredentialLease{} = lease} ->
        {:ok, lease}

      {:ok, attrs} when is_map(attrs) ->
        attrs |> CredentialLease.new() |> normalize_schema_result(:credential_lease)

      _missing_or_invalid ->
        {:error, Error.credential_lease_required()}
    end
  end

  defp fetch_execution_lease(opts, operation, input, context, authorization_opts \\ nil) do
    authorization_opts = authorization_opts || auth_opts(opts)

    case fetch_credential_resolver(opts, context) do
      {:ok, resolver} ->
        Authorization.resolve_lease(operation, input, context, resolver, authorization_opts)

      :error ->
        with {:ok, lease} <- fetch_credential_lease(opts),
             :ok <-
               Authorization.authorize(operation, input, context, lease, authorization_opts) do
          {:ok, lease}
        end
    end
  end

  defp fetch_credential_resolver(opts, %Context{credential_resolver: resolver}) do
    case fetch_option(opts, :credential_resolver) do
      :error when not is_nil(resolver) -> {:ok, resolver}
      result -> result
    end
  end

  defp run_action_handler(%ActionSpec{} = action, input, context) do
    with {:ok, result} <-
           Callback.call(action.handler, :run, [input, context],
             phase: :handler,
             details: %{operation_id: action.id}
           ) do
      normalize_handler_result(result, :handler, action)
    end
  end

  defp run_poll_handler(%TriggerSpec{} = trigger, config, context) do
    with {:ok, result} <-
           Callback.call(trigger.handler, :poll, [config, context],
             phase: :handler,
             details: %{operation_id: trigger.id}
           ) do
      normalize_handler_result(result, :handler, trigger)
    end
  end

  defp normalize_handler_result({:ok, value}, _phase, _operation), do: {:ok, value}

  defp normalize_handler_result(
         {:error, %Error.ProviderError{} = error},
         _phase,
         %ActionSpec{} = action
       ) do
    {:error, Error.with_action_context(error, action)}
  end

  defp normalize_handler_result({:error, %_module{} = error}, phase, operation) do
    if Error.error?(error) do
      {:error, error}
    else
      normalize_handler_result({:error, Map.from_struct(error)}, phase, operation)
    end
  end

  defp normalize_handler_result({:error, reason}, phase, operation) do
    {:error,
     Error.execution("Provider handler failed",
       phase: phase,
       details: %{
         operation_id: operation.id,
         error: Sanitizer.sanitize(reason, :transport)
       }
     )}
  end

  defp normalize_handler_result(result, phase, operation) do
    {:error,
     Error.execution("Provider handler returned an invalid result",
       phase: phase,
       details: %{
         operation_id: operation.id,
         returned: Sanitizer.sanitize(result, :transport)
       }
     )}
  end

  defp validate_signals(%TriggerSpec{} = trigger, signals) when is_list(signals) do
    Enum.reduce_while(signals, {:ok, []}, fn signal, {:ok, acc} ->
      case Zoi.parse(trigger.signal_schema, signal) do
        {:ok, parsed} -> {:cont, {:ok, acc ++ [parsed]}}
        {:error, error} -> {:halt, {:error, Error.zoi(:signal, error, %{trigger_id: trigger.id})}}
      end
    end)
  end

  defp validate_signals(%TriggerSpec{} = trigger, signals) do
    {:error,
     Error.execution("Provider poll handler returned invalid signals",
       phase: :handler,
       details: %{
         operation_id: trigger.id,
         expected: :list,
         returned: Sanitizer.sanitize(signals, :transport)
       }
     )}
  end

  defp parse_schema(schema, value, reason) do
    case Zoi.parse(schema, value) do
      {:ok, parsed} -> {:ok, parsed}
      {:error, errors} -> {:error, Error.zoi(reason, errors)}
    end
  end

  defp parse_output_schema(%ActionSpec{} = action, output) do
    action.output_schema
    |> parse_schema(project_declared_output(output, action.output), :output)
  end

  defp project_declared_output(output, fields) when is_map(output) and is_list(fields) do
    Enum.reduce(fields, %{}, fn %Field{} = field, projected ->
      case fetch_output_field(output, field.name) do
        {:ok, nil} when not field.required? -> projected
        {:ok, value} -> Map.put(projected, field.name, value)
        :error -> projected
      end
    end)
  end

  defp project_declared_output(output, _fields), do: output

  defp fetch_output_field(output, name) do
    case Map.fetch(output, name) do
      {:ok, value} -> {:ok, value}
      :error -> Map.fetch(output, Atom.to_string(name))
    end
  end

  defp normalize_schema_result({:ok, parsed}, _reason), do: {:ok, parsed}
  defp normalize_schema_result({:error, errors}, reason), do: {:error, Error.zoi(reason, errors)}

  defp prepare_ttl_ms(opts) do
    value = get_option(opts, :prepare_ttl_ms) || 300_000

    if is_integer(value) and value > 0 do
      {:ok, value}
    else
      {:error,
       Error.validation("Prepare TTL must be a positive integer",
         reason: :invalid_prepare_ttl,
         subject: value
       )}
    end
  end

  defp request_timeout_ms(opts) do
    case get_option(opts, :request_timeout_ms) do
      nil ->
        {:ok, nil}

      value when is_integer(value) and value > 0 and value <= @max_request_timeout_ms ->
        {:ok, value}

      value ->
        {:error,
         Error.validation("Request timeout must be a positive integer of at most two minutes",
           reason: :invalid_request_timeout,
           subject: value
         )}
    end
  end

  defp earliest_expiry(left, right) do
    case DateTime.compare(left, right) do
      :gt -> right
      _other -> left
    end
  end

  defp prepared_id do
    24
    |> :crypto.strong_rand_bytes()
    |> Base.url_encode64(padding: false)
  end

  defp require_unexpired_prepared(prepared, opts) do
    now = get_option(opts, :now) || DateTime.utc_now()

    if PreparedAction.expired?(prepared, now) do
      {:error,
       Error.auth("Prepared action has expired",
         reason: :prepared_action_expired,
         details: %{prepared_action_id: prepared.id, expires_at: prepared.expires_at}
       )}
    else
      :ok
    end
  end

  # The single source of the fields a prepared action pins. Prepare stores
  # them and commit recomputes and compares them, in this order.
  defp snapshot(integration, action, input, context, lease, opts) do
    with {:ok, lease_hash} <- ExecutionSnapshot.lease_hash(lease) do
      {:ok,
       [
         integration_id: to_string(integration.id),
         action_id: action.id,
         connection_id: context.connection.id,
         actor_hash: ExecutionSnapshot.hash(context.actor),
         input_hash: ExecutionSnapshot.hash(input),
         action_hash: ExecutionSnapshot.action_hash(action),
         connection_hash: ExecutionSnapshot.connection_hash(context.connection),
         lease_hash: lease_hash,
         binding_hash: ExecutionSnapshot.hash(get_option(opts, :binding_ref)),
         risk: action.risk,
         confirmation: action.confirmation,
         confirmation_required?: ExecutionAuthorization.confirmation_required?(action, context),
         execution_id: get_option(opts, :execution_id),
         idempotency_key: get_option(opts, :idempotency_key)
       ]}
    end
  end

  defp require_matching_snapshot(current, prepared, context) do
    changed =
      Enum.find_value(current, fn {field, value} ->
        case Map.fetch(prepared, field) do
          {:ok, prepared_value} when prepared_value == value -> nil
          _changed_or_missing -> field
        end
      end)

    if changed do
      {:error,
       Error.auth("Prepared action state changed before commit",
         reason: :prepared_action_stale,
         connection_id: context.connection.id,
         details: %{prepared_action_id: prepared.id, changed: changed}
       )}
    else
      :ok
    end
  end

  defp fetch_option(opts, key) when is_list(opts), do: Keyword.fetch(opts, key)
  defp fetch_option(opts, key) when is_map(opts), do: Map.fetch(opts, key)

  defp get_option(opts, key) when is_list(opts), do: Keyword.get(opts, key)
  defp get_option(opts, key) when is_map(opts), do: Map.get(opts, key)

  defp auth_opts(opts) do
    %{
      policy: get_option(opts, :policy),
      policy_context: get_option(opts, :policy_context)
    }
  end

  defp telemetry_metadata(%Spec{} = integration, operation_id, opts) do
    context = get_option(opts, :context)
    lease = get_option(opts, :credential_lease)
    connection = context_connection(context)

    %{
      integration_id: integration.id,
      operation_id: operation_id,
      tenant_id: context_field(context, :tenant_id),
      actor_type: actor_type(context),
      connection_id: connection_field(connection, :id),
      auth_profile: connection_field(connection, :profile),
      credential_lease_connection_id: credential_lease_connection_id(lease)
    }
    |> Enum.reject(fn {_key, value} -> is_nil(value) end)
    |> Map.new()
  end

  defp context_connection(%Context{connection: connection}), do: connection
  defp context_connection(%{connection: connection}), do: connection
  defp context_connection(_context), do: nil

  defp context_field(context, field) when is_map(context), do: Map.get(context, field)
  defp context_field(_context, _field), do: nil

  defp actor_type(%Context{actor: actor}), do: actor_type(actor)
  defp actor_type(%{actor: actor}), do: actor_type(actor)
  defp actor_type(%{type: type}), do: type
  defp actor_type(%{"type" => type}), do: type
  defp actor_type(_context), do: nil

  defp connection_field(connection, field) when is_map(connection), do: Map.get(connection, field)
  defp connection_field(_connection, _field), do: nil

  defp credential_lease_connection_id(%{connection_id: connection_id}), do: connection_id
  defp credential_lease_connection_id(_lease), do: nil
end
