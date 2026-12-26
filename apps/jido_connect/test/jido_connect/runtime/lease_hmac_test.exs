defmodule Jido.Connect.Runtime.LeaseHMACTest do
  use ExUnit.Case, async: false

  alias Jido.Connect
  alias Jido.Connect.{CredentialLease, ExecutionSnapshot, PreparedAction, RuntimeFixtures}

  @action "demo.repo.show"
  @input %{repo: "org/repo"}

  setup do
    original = Application.fetch_env(:jido_connect, :lease_hmac_key)

    on_exit(fn ->
      case original do
        :error -> Application.delete_env(:jido_connect, :lease_hmac_key)
        {:ok, key} -> set_key(key)
      end
    end)

    Application.delete_env(:jido_connect, :lease_hmac_key)
    {context, lease} = RuntimeFixtures.context_and_lease()
    lease = %{lease | fields: %{"token" => "test-credential-value"}}
    %{spec: RuntimeFixtures.spec(), opts: [context: context, credential_lease: lease]}
  end

  test "without a key the public map still determines the hash", %{spec: spec, opts: opts} do
    assert {:ok, prepared} = Connect.prepare(spec, @action, @input, opts)

    assert prepared.lease_hash ==
             ExecutionSnapshot.hash(CredentialLease.to_public_map(opts[:credential_lease]))

    assert {:ok, _} = Connect.commit(spec, prepared, @input, rotate(opts))
  end

  test "a keyed snapshot detects field-only rotation and still checks metadata", %{
    spec: spec,
    opts: opts
  } do
    key = :crypto.strong_rand_bytes(32)
    set_key(key)
    assert {:ok, prepared} = Connect.prepare(spec, @action, @input, opts)
    dump = PreparedAction.dump(prepared)
    encoded = :erlang.term_to_binary(dump)
    refute String.contains?(encoded, [key, "test-credential-value"])
    assert {:ok, loaded} = PreparedAction.load(dump)
    assert {:ok, _} = Connect.commit(spec, loaded, @input, opts)
    assert_stale(spec, loaded, rotate(opts))

    assert_stale(
      spec,
      loaded,
      put_in(opts, [:credential_lease, Access.key(:metadata)], %{credential_version: 99})
    )
  end

  test "adding, replacing or removing the key invalidates pending actions", %{
    spec: spec,
    opts: opts
  } do
    assert {:ok, original} = Connect.prepare(spec, @action, @input, opts)
    set_key(:crypto.strong_rand_bytes(32))
    assert_stale(spec, original, opts)
    assert {:ok, keyed} = Connect.prepare(spec, @action, @input, opts)
    set_key(:crypto.strong_rand_bytes(32))
    assert_stale(spec, keyed, opts)
    Application.delete_env(:jido_connect, :lease_hmac_key)
    assert_stale(spec, keyed, opts)
  end

  test "invalid keys fail closed without exposing the value", %{spec: spec, opts: opts} do
    assert {:ok, prepared} = Connect.prepare(spec, @action, @input, opts)

    for invalid <- [nil, 42, "", "invalid-secret"] do
      set_key(invalid)

      assert {:error, %Connect.Error.ValidationError{reason: :invalid_lease_hmac_key} = error} =
               Connect.prepare(spec, @action, @input, opts)

      refute inspect(error) =~ "invalid-secret"

      assert {:error, %Connect.Error.ValidationError{reason: :invalid_lease_hmac_key}} =
               Connect.commit(spec, prepared, @input, opts)
    end
  end

  defp set_key(key), do: Application.put_env(:jido_connect, :lease_hmac_key, key)

  defp rotate(opts),
    do: put_in(opts, [:credential_lease, Access.key(:fields), "token"], "replacement")

  defp assert_stale(spec, prepared, opts) do
    assert {:error,
            %Connect.Error.AuthError{
              reason: :prepared_action_stale,
              details: %{changed: :lease_hash}
            }} =
             Connect.commit(spec, prepared, @input, opts)
  end
end
