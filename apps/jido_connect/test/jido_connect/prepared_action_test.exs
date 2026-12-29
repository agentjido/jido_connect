defmodule Jido.Connect.PreparedActionTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.RuntimeFixtures

  defmodule Handler do
    def run(%{repo: repo}, %{context: %{metadata: %{test_pid: test_pid}}} = runtime) do
      send(test_pid, {:handler_called, repo})
      send(test_pid, {:handler_execution, Map.get(runtime, :execution)})
      {:ok, %{repo: repo}}
    end
  end

  defmodule Preview do
    @behaviour Jido.Connect.ActionPreview

    @impl true
    def preview(%{repo: repo}, %{action_id: action_id}) do
      %{
        repository: repo,
        action: action_id,
        api_token: "must-not-leak"
      }
    end
  end

  defmodule ResultPreview do
    @behaviour Jido.Connect.ActionPreview

    @impl true
    def preview(%{repo: "ok/" <> _rest = repo}, _context), do: {:ok, %{target: repo}}

    def preview(%{repo: "auth/" <> _rest}, _context),
      do: {:error, Connect.Error.auth("Preview denied", reason: :preview_denied)}

    def preview(%{repo: "struct/" <> _rest}, _context), do: {:error, %URI{host: "example.com"}}
    def preview(%{repo: _repo}, _context), do: {:error, :rate_limited}
  end

  defmodule InvalidPreview do
    @behaviour Jido.Connect.ActionPreview

    @impl true
    def preview(_input, _context), do: :invalid
  end

  defmodule ReservedPreview do
    @behaviour Jido.Connect.ActionPreview

    @impl true
    def preview(_input, _context) do
      %{
        action_id: "provider-action",
        connection: %{id: "provider-connection"},
        input_fields: ["provider-field"],
        note: "safe provider detail"
      }
    end
  end

  setup do
    spec =
      RuntimeFixtures.spec(%{
        action: %{
          handler: Handler,
          mutation?: true,
          risk: :write,
          confirmation: :always
        }
      })

    {context, lease} = RuntimeFixtures.context_and_lease()
    context = %{context | metadata: %{test_pid: self()}}

    %{spec: spec, context: context, lease: lease, input: %{repo: "agentjido/jido_connect"}}
  end

  test "prepare does not call the handler and commit calls it once", state do
    assert {:ok, prepared} = prepare(state)
    refute_received {:handler_called, _repo}

    authorization = %{plan_id: prepared.id, approved_by: "user_1"}

    assert {:ok, %{repo: "agentjido/jido_connect"}} =
             commit(state, prepared, authorization)

    assert_received {:handler_called, "agentjido/jido_connect"}
    refute_received {:handler_called, _repo}
  end

  test "commit requires host evidence and a validator", state do
    assert {:ok, prepared} = prepare(state)

    assert {:error, %Connect.Error.AuthError{reason: :execution_authorization_required}} =
             Connect.commit(state.spec, prepared, state.input,
               context: state.context,
               credential_lease: state.lease,
               binding_ref: "binding_1"
             )

    assert {:error, %Connect.Error.AuthError{reason: :execution_authorization_required}} =
             commit(state, prepared, true)

    assert {:error, %Connect.Error.AuthError{reason: :authorization_validator_required}} =
             Connect.commit(state.spec, prepared, state.input,
               context: state.context,
               credential_lease: state.lease,
               binding_ref: "binding_1",
               execution_authorization: %{plan_id: prepared.id}
             )

    refute_received {:handler_called, _repo}
  end

  test "prepare and commit consult a context resolver instead of requiring a lease", state do
    # __MODULE__ has no resolve_lease/3, so reaching the resolver fails resolution.
    context = %{state.context | credential_resolver: __MODULE__}

    assert {:error, %Connect.Error.ExecutionError{phase: :credential_resolution}} =
             Connect.prepare(state.spec, "demo.repo.show", state.input,
               context: context,
               binding_ref: "binding_1"
             )

    assert {:ok, prepared} = prepare(state)
    opts = commit_opts(%{state | context: context}, %{plan_id: prepared.id})

    assert {:error, %Connect.Error.ExecutionError{phase: :credential_resolution}} =
             Connect.commit(
               state.spec,
               prepared,
               state.input,
               Keyword.delete(opts, :credential_lease)
             )

    refute_received {:handler_called, _repo}
  end

  test "commit loads an approval validator module from the code path", state do
    assert {:ok, prepared} = prepare(state)
    module = Module.concat(__MODULE__, "UnloadedApproval#{System.unique_integer([:positive])}")
    dir = Path.join(System.tmp_dir!(), "jido_approval_#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)

    {:module, ^module, beam, _} =
      Module.create(
        module,
        quote do
          def validate(evidence, plan, _context), do: evidence.plan_id == plan.id
        end,
        Macro.Env.location(__ENV__)
      )

    File.write!(Path.join(dir, "#{module}.beam"), beam)
    Code.prepend_path(dir)
    :code.purge(module)
    :code.delete(module)
    refute function_exported?(module, :validate, 3)

    on_exit(fn ->
      Code.delete_path(dir)
      :code.purge(module)
      :code.delete(module)
      File.rm_rf!(dir)
    end)

    assert {:ok, %{repo: "agentjido/jido_connect"}} =
             Connect.commit(
               state.spec,
               prepared,
               state.input,
               commit_opts(state, %{plan_id: prepared.id})
               |> Keyword.put(:authorization_validator, module)
             )
  end

  test "commit reports a missing approval validator module", state do
    assert {:ok, prepared} = prepare(state)
    missing = Module.concat(__MODULE__, "MissingApprovalValidator")

    assert {:error, %Connect.Error.ConfigError{key: :authorization_validator}} =
             Connect.commit(
               state.spec,
               prepared,
               state.input,
               commit_opts(state, %{plan_id: prepared.id})
               |> Keyword.put(:authorization_validator, missing)
             )
  end

  test "commit rejects input, binding, and credential revision changes", state do
    assert {:ok, prepared} = prepare(state)
    authorization = %{plan_id: prepared.id}

    assert_stale(
      Connect.commit(
        state.spec,
        prepared,
        %{repo: "different/repo"},
        commit_opts(state, authorization)
      ),
      :input_hash
    )

    assert_stale(
      Connect.commit(
        state.spec,
        prepared,
        state.input,
        Keyword.put(commit_opts(state, authorization), :binding_ref, "binding_2")
      ),
      :binding_hash
    )

    changed_lease = %{state.lease | metadata: %{credential_version: 2}}

    assert_stale(
      Connect.commit(
        state.spec,
        prepared,
        state.input,
        Keyword.put(commit_opts(state, authorization), :credential_lease, changed_lease)
      ),
      :lease_hash
    )

    refute_received {:handler_called, _repo}
  end

  test "commit rejects a changed authorization contract", state do
    action = hd(state.spec.actions)
    guarded_spec = %{state.spec | actions: [%{action | host_policy_required?: true}]}

    assert {:ok, prepared} =
             Connect.prepare(guarded_spec, action.id, state.input,
               context: state.context,
               credential_lease: state.lease,
               binding_ref: "binding_1",
               policy: fn _operation, _input, _context, _connection -> :ok end
             )

    assert_stale(
      Connect.commit(
        state.spec,
        prepared,
        state.input,
        commit_opts(state, %{plan_id: prepared.id})
      ),
      :action_hash
    )

    refute_received {:handler_called, _repo}
  end

  test "action snapshots include policy, profile, and schema changes", state do
    action = hd(state.spec.actions)
    original = Connect.ExecutionSnapshot.action_hash(action)

    changes = [
      %{policies: [:reviewed]},
      %{auth_profile: :installation},
      %{auth_profiles: [:user, :installation]},
      %{input_schema: Zoi.object(%{repo: Zoi.string(), note: Zoi.string() |> Zoi.optional()})},
      %{output_schema: Zoi.object(%{repo: Zoi.string(), note: Zoi.string() |> Zoi.optional()})},
      %{input_json_schema_overlay: %{"description" => "Revised input"}}
    ]

    for change <- changes do
      refute Connect.ExecutionSnapshot.action_hash(struct(action, change)) == original
    end
  end

  test "commit rejects an expired prepared action", state do
    now = DateTime.utc_now()
    lease = %{state.lease | expires_at: DateTime.add(now, 60, :second)}

    assert {:ok, prepared} =
             Connect.prepare(state.spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: lease,
               binding_ref: "binding_1",
               prepare_ttl_ms: 1_000,
               now: now
             )

    assert {:error, %Connect.Error.AuthError{reason: :prepared_action_expired}} =
             Connect.commit(state.spec, prepared, state.input,
               context: state.context,
               credential_lease: lease,
               binding_ref: "binding_1",
               now: DateTime.add(now, 1, :second)
             )

    refute_received {:handler_called, _repo}
  end

  test "commit rejects a prepared action that expires during approval", state do
    lease = %{state.lease | expires_at: DateTime.add(DateTime.utc_now(), 100, :millisecond)}

    assert {:ok, prepared} =
             Connect.prepare(state.spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: lease,
               binding_ref: "binding_1",
               prepare_ttl_ms: 100
             )

    opts =
      state
      |> Map.put(:lease, lease)
      |> commit_opts(%{plan_id: prepared.id})
      |> Keyword.put(:authorization_validator, fn evidence, prepared, _context ->
        send(self(), :approval_started)
        RuntimeFixtures.await_wall_clock(prepared.expires_at)
        evidence.plan_id == prepared.id
      end)

    result = Connect.commit(state.spec, prepared, state.input, opts)

    assert_received :approval_started
    assert {:error, %Connect.Error.AuthError{reason: :prepared_action_expired}} = result
    refute_received {:handler_called, _repo}
  end

  test "commit advances a supplied clock during approval", state do
    now = ~U[2026-08-17 15:00:00Z]

    assert {:ok, prepared} =
             Connect.prepare(state.spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease,
               binding_ref: "binding_1",
               prepare_ttl_ms: 500,
               now: now
             )

    # Commit starts 1 µs before expiry, so any time spent in approval expires it.
    opts =
      state
      |> commit_opts(%{plan_id: prepared.id})
      |> Keyword.put(:now, DateTime.add(prepared.expires_at, -1, :microsecond))
      |> Keyword.put(:authorization_validator, fn _evidence, _prepared, _context ->
        send(self(), :approval_started)
        true
      end)

    result = Connect.commit(state.spec, prepared, state.input, opts)

    assert_received :approval_started
    assert {:error, %Connect.Error.AuthError{reason: :prepared_action_expired}} = result
    refute_received {:handler_called, _repo}
  end

  test "direct mutation invocation can be denied", state do
    assert {:error, %Connect.Error.AuthError{reason: :execution_authorization_required}} =
             Connect.invoke(state.spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease,
               direct_mutation_mode: :deny
             )

    refute_received {:handler_called, _repo}
  end

  test "reads stay direct and required-for-AI depends on the actor", state do
    read_spec = RuntimeFixtures.spec()

    assert {:ok, %{repo: "agentjido/jido_connect"}} =
             Connect.invoke(read_spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease,
               direct_mutation_mode: :deny
             )

    ai_spec =
      RuntimeFixtures.spec(%{
        action: %{
          handler: Handler,
          mutation?: true,
          risk: :write,
          confirmation: :required_for_ai
        }
      })

    assert {:ok, user_prepared} =
             Connect.prepare(ai_spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease
             )

    refute user_prepared.confirmation_required?

    ai_context = %{state.context | actor: %{id: "persona_1", type: :agent}}

    assert {:ok, ai_prepared} =
             Connect.prepare(ai_spec, "demo.repo.show", state.input,
               context: ai_context,
               credential_lease: state.lease
             )

    assert ai_prepared.confirmation_required?
  end

  test "commit rejects a changed actor before a required-for-AI action runs", state do
    ai_spec =
      RuntimeFixtures.spec(%{
        action: %{
          handler: Handler,
          mutation?: true,
          risk: :write,
          confirmation: :required_for_ai
        }
      })

    assert {:ok, prepared} =
             Connect.prepare(ai_spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease
             )

    refute prepared.confirmation_required?

    for actor <- [%{id: "persona_1", type: :agent}, %{id: "user_2", type: :user}] do
      changed_context = %{state.context | actor: actor}

      assert_stale(
        Connect.commit(ai_spec, prepared, state.input,
          context: changed_context,
          credential_lease: state.lease
        ),
        :actor_hash
      )
    end

    refute_received {:handler_called, _repo}

    assert {:ok, %{repo: "agentjido/jido_connect"}} =
             Connect.commit(ai_spec, prepared, state.input,
               context: state.context,
               credential_lease: state.lease
             )
  end

  test "commit rejects a stored confirmation flag that disagrees with the action", state do
    assert {:ok, prepared} = prepare(state)
    tampered = %{prepared | confirmation_required?: false}

    assert_stale(
      Connect.commit(state.spec, tampered, state.input,
        context: state.context,
        credential_lease: state.lease,
        binding_ref: "binding_1"
      ),
      :confirmation_required?
    )

    refute_received {:handler_called, _repo}
  end

  test "destructive risk always requires confirmation", state do
    destructive_spec =
      RuntimeFixtures.spec(%{
        action: %{risk: :destructive, mutation?: true, confirmation: :required_for_ai}
      })

    assert {:ok, prepared} =
             Connect.prepare(destructive_spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease
             )

    assert prepared.confirmation_required?
  end

  test "provider previews are pure, useful, and sanitized", state do
    spec =
      RuntimeFixtures.spec(%{
        action: %{
          handler: Handler,
          preview: Preview,
          mutation?: true,
          risk: :write,
          confirmation: :always
        }
      })

    assert {:ok, prepared} = prepare(%{state | spec: spec})

    assert prepared.preview["repository"] == "agentjido/jido_connect"
    assert prepared.preview["action"] == "demo.repo.show"
    assert prepared.preview["api_token"] == "[redacted]"
    assert prepared.preview.action_id == "demo.repo.show"
    assert prepared.preview.connection.id == "conn_1"
    refute_received {:handler_called, _repo}
  end

  test "provider previews cannot replace reserved metadata after JSON storage", state do
    spec =
      RuntimeFixtures.spec(%{
        action: %{
          handler: Handler,
          preview: ReservedPreview,
          mutation?: true,
          risk: :write,
          confirmation: :always
        }
      })

    assert {:ok, prepared} = prepare(%{state | spec: spec})
    dump = Connect.PreparedAction.dump(prepared)

    assert prepared.preview.action_id == "demo.repo.show"
    assert prepared.preview.connection.id == "conn_1"
    assert prepared.preview.input_fields == ["repo"]
    assert prepared.preview["note"] == "safe provider detail"
    refute Map.has_key?(prepared.preview, "action_id")
    refute Map.has_key?(prepared.preview, "connection")
    refute Map.has_key?(prepared.preview, "input_fields")
    assert dump["preview"]["action_id"] == "demo.repo.show"
    assert dump["preview"]["connection"]["id"] == "conn_1"
    assert dump["preview"]["input_fields"] == ["repo"]
  end

  test "prepare rejects invalid provider preview results", state do
    spec = RuntimeFixtures.spec(%{action: %{preview: InvalidPreview}})

    assert {:error, %Connect.Error.ExecutionError{phase: :preview}} =
             prepare(%{state | spec: spec})

    refute_received {:handler_called, _repo}
  end

  test "prepare normalizes tagged provider preview results", state do
    spec = RuntimeFixtures.spec(%{action: %{preview: ResultPreview}})
    state = %{state | spec: spec}

    assert {:ok, prepared} = prepare(%{state | input: %{repo: "ok/repo"}})
    assert prepared.preview["target"] == "ok/repo"

    assert {:error, %Connect.Error.AuthError{reason: :preview_denied}} =
             prepare(%{state | input: %{repo: "auth/repo"}})

    assert {:error,
            %Connect.Error.ExecutionError{
              phase: :preview,
              details: %{operation_id: "demo.repo.show", error: %{"host" => "example.com"}}
            }} = prepare(%{state | input: %{repo: "struct/repo"}})

    assert {:error,
            %Connect.Error.ExecutionError{
              phase: :preview,
              details: %{error: "rate_limited"}
            }} = prepare(%{state | input: %{repo: "other/repo"}})
  end

  test "previews list string and unsupported input keys by name", state do
    action = hd(state.spec.actions)

    assert {:ok, %{input_fields: ["repo", "unknown", "zeta"]}} =
             Connect.ExecutionSnapshot.preview(
               action,
               %{"zeta" => 1, {:nested, :key} => 2, repo: "a/b"},
               state.context.connection
             )
  end

  test "expired? compares the expiry with the current time by default", state do
    assert {:ok, prepared} = prepare(state)

    refute Connect.PreparedAction.expired?(prepared)
    assert Connect.PreparedAction.expired?(%{prepared | expires_at: ~U[2020-01-01 00:00:00Z]})
  end

  test "dump converts host-supplied preview terms to JSON-safe values", state do
    assert {:ok, prepared} = prepare(state)

    preview = %{
      :at => ~U[2026-01-02 03:04:05Z],
      :pair => {:ok, 1},
      :mode => :fast,
      :ref => self(),
      1 => "one"
    }

    dumped = Connect.PreparedAction.dump(%{prepared | preview: preview})

    assert dumped["preview"] == %{
             "at" => "2026-01-02T03:04:05Z",
             "pair" => ["ok", 1],
             "mode" => "fast",
             "ref" => inspect(self()),
             "1" => "one"
           }

    assert Jason.encode!(dumped)
  end

  test "load accepts atom integration ids, atoms, and DateTime values", state do
    assert {:ok, prepared} = prepare(state)
    dump = Connect.PreparedAction.dump(prepared)

    assert {:ok, loaded} =
             dump
             |> Map.merge(%{
               "integration_id" => :demo,
               "risk" => :write,
               "prepared_at" => prepared.prepared_at
             })
             |> Connect.PreparedAction.load()

    assert loaded.integration_id == "demo"
    assert loaded.risk == :write
    assert loaded.prepared_at == prepared.prepared_at
  end

  test "load reports the first malformed field", state do
    assert {:ok, prepared} = prepare(state)
    dump = Connect.PreparedAction.dump(prepared)

    cases = [
      {Map.delete(dump, "version"), %{missing: :version}},
      {Map.put(dump, "integration_id", 42), %{field: :integration_id, expected: :string}},
      {Map.put(dump, "risk", 42), %{field: :risk, expected: :existing_atom_name}},
      {Map.put(dump, "confirmation", "never_defined_confirmation_#{System.unique_integer()}"),
       %{field: :confirmation, expected: :existing_atom_name}},
      {Map.put(dump, "prepared_at", 42), %{field: :prepared_at, expected: :iso8601_datetime}},
      {Map.put(dump, "confirmation_required", "yes"),
       %{field: :confirmation_required, expected: :boolean}},
      {Map.put(dump, "preview", "none"), %{field: :preview, expected: :map}},
      {Map.delete(dump, "lease_hash"), %{field: :lease_hash, expected: :string}},
      {Map.put(dump, "execution_id", 42), %{field: :execution_id, expected: :string_or_nil}}
    ]

    for {payload, details} <- cases do
      assert {:error,
              %Connect.Error.ValidationError{
                reason: :invalid_prepared_action_dump,
                details: ^details
              }} = Connect.PreparedAction.load(payload)
    end

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_prepared_action_dump,
              details: %{expected: :map}
            }} = Connect.PreparedAction.load("not a map")
  end

  test "the prepared value does not retain input or credential fields", state do
    secret_lease = %{state.lease | fields: %{access_token: "secret-value"}}

    assert {:ok, prepared} =
             prepare(%{state | lease: secret_lease, input: %{repo: "private/repository"}})

    rendered = inspect(prepared)
    public = inspect(Connect.PreparedAction.to_public_map(prepared))

    refute rendered =~ "private/repository"
    refute rendered =~ "secret-value"
    refute public =~ "private/repository"
    refute public =~ "secret-value"
    assert prepared.preview.input_fields == ["repo"]
    assert prepared.preview.connection.id == "conn_1"
  end

  test "dump and load survive a JSON storage round trip", state do
    stored_state = %{
      state
      | input: %{repo: "private/repository"},
        lease: %{state.lease | fields: %{access_token: "secret-value"}}
    }

    assert {:ok, prepared} = prepare(stored_state)

    dump = Connect.PreparedAction.dump(prepared)
    encoded = Jason.encode!(dump)
    decoded = Jason.decode!(encoded)

    refute encoded =~ "private/repository"
    refute encoded =~ "secret-value"
    assert decoded["version"] == Connect.PreparedAction.format_version()
    assert decoded["actor_hash"] == prepared.actor_hash

    assert {:ok, loaded} = Connect.PreparedAction.load(decoded)
    assert Connect.PreparedAction.dump(loaded) == decoded
    assert loaded.prepared_at == prepared.prepared_at
    assert loaded.expires_at == prepared.expires_at

    assert {:ok, %{repo: "private/repository"}} =
             commit(stored_state, loaded, %{plan_id: loaded.id})

    assert_received {:handler_called, "private/repository"}
  end

  test "load restores an integration id that is not in the atom table", state do
    assert {:ok, prepared} = prepare(state)
    integration_id = "fresh_beam_integration_#{System.unique_integer([:positive])}"
    dump = prepared |> Connect.PreparedAction.dump() |> Map.put("integration_id", integration_id)

    refute existing_atom?(integration_id)
    assert {:ok, loaded} = Connect.PreparedAction.load(dump)
    assert loaded.integration_id == integration_id
    refute existing_atom?(integration_id)
  end

  test "load rejects unknown versions and malformed dumps", state do
    assert {:ok, prepared} = prepare(state)
    dump = Connect.PreparedAction.dump(prepared)

    for unsupported_version <- [1, 3] do
      assert {:error,
              %Connect.Error.ValidationError{
                reason: :unsupported_prepared_action_version,
                subject: ^unsupported_version
              }} = Connect.PreparedAction.load(Map.put(dump, "version", unsupported_version))
    end

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_prepared_action_dump,
              details: %{field: :expires_at}
            }} = Connect.PreparedAction.load(Map.put(dump, "expires_at", "not-a-date"))
  end

  test "commit freezes the execution and idempotency identifiers", state do
    assert {:ok, prepared} =
             Connect.prepare(state.spec, "demo.repo.show", state.input,
               context: state.context,
               credential_lease: state.lease,
               binding_ref: "binding_1",
               execution_id: "execution_1",
               idempotency_key: "idempotency_1"
             )

    authorization = %{plan_id: prepared.id}

    assert_stale(
      Connect.commit(
        state.spec,
        prepared,
        state.input,
        commit_opts(state, authorization) ++ [idempotency_key: "idempotency_1"]
      ),
      :execution_id
    )

    assert {:ok, _output} =
             Connect.commit(
               state.spec,
               prepared,
               state.input,
               commit_opts(state, authorization) ++
                 [execution_id: "execution_1", idempotency_key: "idempotency_1"]
             )

    assert_received {:handler_execution,
                     %{
                       id: "execution_1",
                       idempotency_key: "idempotency_1",
                       prepared_action_id: prepared_id
                     }}

    assert prepared_id == prepared.id
  end

  defp prepare(state) do
    Connect.prepare(state.spec, "demo.repo.show", state.input,
      context: state.context,
      credential_lease: state.lease,
      binding_ref: "binding_1"
    )
  end

  defp commit(state, prepared, authorization) do
    Connect.commit(
      state.spec,
      prepared,
      state.input,
      commit_opts(state, authorization)
    )
  end

  defp commit_opts(state, authorization) do
    [
      context: state.context,
      credential_lease: state.lease,
      binding_ref: "binding_1",
      execution_authorization: authorization,
      authorization_validator: fn evidence, prepared, _context ->
        evidence.plan_id == prepared.id
      end
    ]
  end

  defp assert_stale(result, field) do
    assert {:error,
            %Connect.Error.AuthError{
              reason: :prepared_action_stale,
              details: %{changed: ^field}
            }} = result
  end

  defp existing_atom?(value) do
    is_atom(String.to_existing_atom(value))
  rescue
    ArgumentError -> false
  end
end
