defmodule Jido.Connect.Runtime.FollowupsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.RuntimeFixtures

  defmodule MetadataResolver do
    @behaviour Jido.Connect.CredentialResolver

    @impl true
    def resolve_lease(%{metadata: %{lease: lease}}, _operation_id, _input), do: {:ok, lease}
  end

  defmodule ObservedPollHandler do
    def poll(_config, %{context: %{metadata: %{test_pid: test_pid}}} = runtime) do
      send(test_pid, {:poll_runtime, Map.take(runtime, [:provider_client, :request_timeout_ms])})
      {:ok, %{signals: [], checkpoint: nil}}
    end
  end

  @input %{repo: "org/repo"}

  def forward_stop([:jido, :connect, operation, :stop], _measurements, metadata, test_pid) do
    if self() == test_pid, do: send(test_pid, {:stop, operation, metadata})
  end

  defp resolver_context(lease) do
    {context, _lease} = RuntimeFixtures.context_and_lease()
    %{context | credential_resolver: MetadataResolver, metadata: %{lease: lease}}
  end

  defp lease(expires_in_ms \\ 60_000) do
    Connect.CredentialLease.new!(%{
      connection_id: "conn_1",
      expires_at: DateTime.add(DateTime.utc_now(), expires_in_ms, :millisecond),
      fields: %{}
    })
  end

  # #160
  test "prepare and commit obtain the lease from a credential resolver" do
    spec = RuntimeFixtures.spec()
    lease = lease()

    assert {:ok, prepared} =
             Connect.prepare(spec, "demo.repo.show", @input, context: resolver_context(lease))

    assert {:ok, %{repo: "org/repo"}} =
             Connect.commit(spec, prepared, @input, context: resolver_context(lease))

    rotated = %{lease | expires_at: DateTime.add(lease.expires_at, 1, :second)}

    assert {:error,
            %Connect.Error.AuthError{
              reason: :prepared_action_stale,
              details: %{changed: :lease_hash}
            }} = Connect.commit(spec, prepared, @input, context: resolver_context(rotated))
  end

  # #162
  test "commit checks lease expiry against the :now option" do
    spec = RuntimeFixtures.spec()
    {context, _lease} = RuntimeFixtures.context_and_lease()
    lease = lease(100)
    past = DateTime.add(DateTime.utc_now(), -3_600, :second)

    assert {:ok, prepared} =
             Connect.prepare(spec, "demo.repo.show", @input,
               context: context,
               credential_lease: lease,
               now: past
             )

    # The lease is now expired on the wall clock but not at the caller's clock.
    RuntimeFixtures.await_wall_clock(lease.expires_at)

    assert {:ok, %{repo: "org/repo"}} =
             Connect.commit(spec, prepared, @input,
               context: context,
               credential_lease: lease,
               now: DateTime.add(past, 1, :second)
             )
  end

  # #163
  test "poll passes provider_client and a validated request_timeout_ms to the handler" do
    spec = RuntimeFixtures.spec(%{trigger: %{handler: ObservedPollHandler}})
    {context, lease} = RuntimeFixtures.context_and_lease()
    context = %{context | metadata: %{test_pid: self()}}
    opts = [context: context, credential_lease: lease, provider_client: :client]

    assert {:error, %Connect.Error.ValidationError{reason: :invalid_request_timeout, subject: -5}} =
             Connect.poll(spec, "demo.repo.changed", @input, [{:request_timeout_ms, -5} | opts])

    refute_received {:poll_runtime, _runtime}

    assert {:ok, %{signals: []}} =
             Connect.poll(spec, "demo.repo.changed", @input, [
               {:request_timeout_ms, 1_000} | opts
             ])

    assert_received {:poll_runtime, %{provider_client: :client, request_timeout_ms: 1_000}}
  end

  # #164
  test "stop telemetry reports the connection of a resolved lease" do
    test_pid = self()
    handler_id = {__MODULE__, make_ref()}

    :ok =
      :telemetry.attach_many(
        handler_id,
        for(
          operation <- [:invoke, :poll, :prepare, :commit],
          do: [:jido, :connect, operation, :stop]
        ),
        &__MODULE__.forward_stop/4,
        test_pid
      )

    on_exit(fn -> :telemetry.detach(handler_id) end)

    spec = RuntimeFixtures.spec()
    lease = lease()
    opts = [context: resolver_context(lease)]

    assert {:ok, _output} = Connect.invoke(spec, "demo.repo.show", @input, opts)
    assert {:ok, _result} = Connect.poll(spec, "demo.repo.changed", @input, opts)
    assert {:ok, prepared} = Connect.prepare(spec, "demo.repo.show", @input, opts)
    assert {:ok, _output} = Connect.commit(spec, prepared, @input, opts)

    for operation <- [:invoke, :poll, :prepare, :commit] do
      assert_received {:stop, ^operation, metadata}
      assert metadata.credential_lease_connection_id == "conn_1"
      refute Map.has_key?(metadata, :credential_lease)
    end
  end

  # #165
  test "prepare and commit report malformed operations like invoke" do
    assert {:error, invoke_error} = Connect.invoke(RuntimeFixtures.Integration, :bad, %{})
    assert {:error, prepare_error} = Connect.prepare(RuntimeFixtures.Integration, :bad, %{})

    assert %Connect.Error.ValidationError{
             reason: :invalid_action_id,
             subject: :bad,
             details: %{input_type: :map, opts_type: :list}
           } = prepare_error

    assert Map.take(prepare_error, [:reason, :subject, :details]) ==
             Map.take(invoke_error, [:reason, :subject, :details])

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_commit,
              subject: %{},
              details: %{input_type: :map, opts_type: :list}
            }} = Connect.commit(RuntimeFixtures.Integration, %{}, %{})
  end

  # #169
  test "commit reports a prepared action missing a snapshot field as stale" do
    spec = RuntimeFixtures.spec()
    {context, lease} = RuntimeFixtures.context_and_lease()
    opts = [context: context, credential_lease: lease]

    assert {:ok, prepared} = Connect.prepare(spec, "demo.repo.show", @input, opts)
    drifted = Map.delete(prepared, :binding_hash)

    assert {:error,
            %Connect.Error.AuthError{
              reason: :prepared_action_stale,
              details: %{changed: :binding_hash}
            }} = Connect.commit(spec, drifted, @input, opts)
  end
end
