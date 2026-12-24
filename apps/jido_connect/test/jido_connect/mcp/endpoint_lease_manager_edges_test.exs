defmodule Jido.Connect.MCP.EndpointLeaseManagerEdgesTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.{Connection, CredentialLease}
  alias Jido.Connect.Error.{AuthError, ExecutionError, ValidationError}
  alias Jido.Connect.MCP.{ClientSource, Endpoint, EndpointLeaseManager}

  @moduletag :capture_log

  defmodule HostClient do
    @behaviour Jido.Connect.MCP.Client

    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}
  end

  defmodule FailingStartClient do
    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}

    def start_client(%Endpoint{client_options: client_options}) do
      case Keyword.fetch!(client_options, :start_result) do
        :raise -> raise "client start crashed"
        result -> result
      end
    end

    def stop_client(_ref), do: :ok
  end

  setup do
    connection = connection("lease-edges-#{System.unique_integer([:positive])}")
    on_exit(fn -> EndpointLeaseManager.force_stop(connection) end)
    %{connection: connection}
  end

  test "start_link/1 accepts a separate registered name" do
    name = :"lease_manager_#{System.unique_integer([:positive])}"
    pid = start_supervised!({EndpointLeaseManager, name: name, drain_timeout_ms: 10})
    assert Process.whereis(name) == pid
    refute Process.whereis(EndpointLeaseManager) == pid

    default = Process.whereis(EndpointLeaseManager)
    assert {:error, {:already_started, ^default}} = EndpointLeaseManager.start_link()
  end

  describe "client start failures" do
    test "report only the failure kind", %{connection: connection} do
      expectations = [
        {{:error, :econnrefused}, :econnrefused},
        {{:error, {:connection_error, %{token: "secret"}}}, :connection_error},
        {{:error, {:unsupported_transport, :sse, :arbor_mcp}}, :unsupported_transport},
        {{:error, "secret failure"}, :client_start_failed},
        {:unexpected, :invalid_result}
      ]

      for {start_result, reason} <- expectations do
        assert {:error,
                %ExecutionError{
                  phase: :client_start,
                  details: %{reason: ^reason}
                } = error} =
                 EndpointLeaseManager.acquire(
                   connection,
                   lease(connection, 1),
                   owned_source(start_result)
                 )

        refute inspect(error) =~ "secret"
      end

      assert [] = EndpointLeaseManager.ownership(connection)
    end

    test "a crashed start reports a generic failure", %{connection: connection} do
      assert {:error,
              %ExecutionError{phase: :client_start, details: %{reason: :client_start_failed}}} =
               EndpointLeaseManager.acquire(
                 connection,
                 lease(connection, 1),
                 owned_source(:raise)
               )

      assert [] = EndpointLeaseManager.ownership(connection)
    end
  end

  describe "fences" do
    test "reject invalid and lower versions", %{connection: connection} do
      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               EndpointLeaseManager.fence(connection,
                 connection_revision: -1,
                 credential_version: 1
               )

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               EndpointLeaseManager.fence(connection, connection_revision: 7)

      assert :ok =
               EndpointLeaseManager.fence(connection,
                 connection_revision: 7,
                 credential_version: 2
               )

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               EndpointLeaseManager.fence(connection,
                 connection_revision: 6,
                 credential_version: 2
               )

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               EndpointLeaseManager.fence(connection,
                 connection_revision: 7,
                 credential_version: 1
               )

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               EndpointLeaseManager.acquire(connection, lease(connection, 1), host_source(:a))

      assert {:ok, token} =
               EndpointLeaseManager.acquire(connection, lease(connection, 2), host_source(:a))

      assert :ok = EndpointLeaseManager.release(token)
    end

    test "rejects connection keys without tenant and connection ids" do
      for key <- [{"", "connection"}, {"tenant", ""}, :not_a_connection] do
        assert {:error, %ValidationError{reason: :invalid_mcp_connection_key}} =
                 EndpointLeaseManager.fence(key, connection_revision: 1, credential_version: 1)
      end
    end
  end

  test "a different client source cannot reuse the accepted ownership versions", %{
    connection: connection
  } do
    assert {:ok, token} =
             EndpointLeaseManager.acquire(
               connection,
               lease(connection, 1),
               host_source(:host_ref, "2025-06-18")
             )

    assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
             EndpointLeaseManager.acquire(
               connection,
               lease(connection, 1),
               host_source(:host_ref, "2026-07-28")
             )

    assert [%{generation: 1, active: 1}] = EndpointLeaseManager.ownership(connection)
    assert :ok = EndpointLeaseManager.release(token)
  end

  test "a token without an expiry is not dispatchable", %{connection: connection} do
    assert {:ok, token} =
             EndpointLeaseManager.acquire(connection, lease(connection, 1), host_source(:a))

    assert :ok = EndpointLeaseManager.ensure_dispatchable(token)

    assert {:error, %AuthError{reason: :mcp_endpoint_lease_revoked}} =
             EndpointLeaseManager.ensure_dispatchable(Map.delete(token, :expires_at))

    assert :ok = EndpointLeaseManager.release(token)
  end

  test "schema binding requires an active generation", %{connection: connection} do
    assert {:ok, token} =
             EndpointLeaseManager.acquire(connection, lease(connection, 1), host_source(:a))

    assert :ok = EndpointLeaseManager.bind_schema(token, "echo", "hash-1")
    assert :ok = EndpointLeaseManager.bind_schema(token, "echo", "hash-1")
    assert :ok = EndpointLeaseManager.revoke(connection)

    assert {:error, %AuthError{reason: :mcp_endpoint_lease_revoked}} =
             EndpointLeaseManager.bind_schema(token, "echo", "hash-1")

    assert :ok = EndpointLeaseManager.release(token)
    assert [] = EndpointLeaseManager.ownership(connection)
  end

  test "dispatch releases its use when the operation exits or throws", %{connection: connection} do
    assert {:ok, token} =
             EndpointLeaseManager.acquire(connection, lease(connection, 1), host_source(:a))

    assert catch_exit(EndpointLeaseManager.dispatch(token, fn -> exit(:operation_exit) end)) ==
             :operation_exit

    assert catch_throw(EndpointLeaseManager.dispatch(token, fn -> throw(:operation_throw) end)) ==
             :operation_throw

    assert [%{active: 1}] = EndpointLeaseManager.ownership(connection)
    assert {:ok, :done, false} = EndpointLeaseManager.dispatch(token, fn -> :done end)
    assert :ok = EndpointLeaseManager.release(token)
    assert [%{active: 0}] = EndpointLeaseManager.ownership(connection)
  end

  defp connection(id) do
    Connection.new!(%{
      id: id,
      provider: :mcp,
      profile: :endpoint,
      tenant_id: "tenant_1",
      owner_type: :tenant,
      owner_id: "tenant_1",
      status: :connected,
      metadata: %{connection_revision: 7}
    })
  end

  defp lease(connection, version) do
    CredentialLease.from_connection!(connection, %{mcp_client_ref: :unused},
      expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
      metadata: %{credential_version: version}
    )
  end

  defp host_source(ref), do: %ClientSource{module: HostClient, ref: ref, ownership: :host}

  defp host_source(ref, protocol_version) do
    {:ok, endpoint} =
      Endpoint.new("host", %{
        transport: {:stdio, command: "echo"},
        client_info: %{name: "x"},
        protocol_version: protocol_version
      })

    %{host_source(ref) | endpoint: endpoint}
  end

  defp owned_source(start_result) do
    {:ok, endpoint} =
      Endpoint.new("owned", %{
        transport: {:stdio, command: "echo"},
        client_info: %{name: "lease-edges"},
        client_options: [start_result: start_result]
      })

    %ClientSource{module: FailingStartClient, endpoint: endpoint, ownership: :connect}
  end
end
