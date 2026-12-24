defmodule Jido.Connect.MCP.SessionLifecycleTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.{Connection, Context, CredentialLease}
  alias Jido.Connect.Error.{AuthError, ConfigError, ValidationError}
  alias Jido.Connect.MCP.{EndpointLeaseManager, Session}

  @tools %{"toolsListChanged" => true}

  defmodule Policy do
    def authorize(_, _, _, _), do: :ok
  end

  defmodule Server do
    use Arbor.MCP.Server.Handler
    use Arbor.MCP.Server.DSL, name: "session-lifecycle", version: "1.0.0"

    resource "test://document", "Document" do
      mime_type("text/plain")
      read(fn _, state -> {:ok, "document content", state} end)
    end
  end

  defmodule NonArborClient do
    @behaviour Jido.Connect.MCP.Client

    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}
  end

  defmodule RevokingClient do
    @moduledoc false
    use GenServer

    def start_link(opts), do: GenServer.start_link(__MODULE__, opts)

    @impl true
    def init(opts), do: {:ok, Map.new(opts)}

    @impl true
    def handle_call({:register_notification_listener, _filter, _subscriber}, _from, state) do
      :ok = EndpointLeaseManager.revoke(state.connection)
      {:reply, {:error, :use_listen}, state}
    end

    def handle_call({:open_subscription, subscription, requested}, _from, state) do
      send(subscription, {
        :client_subscription_acknowledged,
        1,
        %{
          "_meta" => %{"io.modelcontextprotocol/subscriptionId" => 1},
          "notifications" => requested
        }
      })

      {:reply, {:ok, 1}, state}
    end

    @impl true
    def handle_cast({:close_subscription, _subscription, id, _reason}, state) do
      send(state.observer, {:subscription_closed, id})
      {:noreply, state}
    end
  end

  setup do
    previous = Application.get_env(:jido_connect, :mcp_clients)

    server =
      start_supervised!(
        {Arbor.MCP.Server, handler: Server, transport: :test, protocol_mode: :modern_only}
      )

    client =
      start_supervised!(
        {Arbor.MCP.Client,
         transport: :test, server: server, protocol_mode: :modern_only, health_check_interval: nil}
      )

    connection =
      Connection.new!(%{
        id: "session-lifecycle-#{System.unique_integer([:positive])}",
        provider: :mcp,
        profile: :endpoint,
        tenant_id: "tenant",
        owner_type: :tenant,
        owner_id: "tenant",
        status: :connected,
        metadata: %{mcp_endpoint_id: "test", connection_revision: 1},
        scopes: [
          "mcp:endpoint:test",
          "mcp:notifications:listen",
          "mcp:tools:list",
          "mcp:resources:list",
          "mcp:prompts:list",
          "mcp:resources:read",
          "mcp:resource:test://document"
        ]
      })

    context =
      Context.new!(%{
        tenant_id: "tenant",
        actor: %{id: "user", type: :user},
        connection: connection
      })

    on_exit(fn ->
      EndpointLeaseManager.force_stop(connection)

      if is_nil(previous),
        do: Application.delete_env(:jido_connect, :mcp_clients),
        else: Application.put_env(:jido_connect, :mcp_clients, previous)
    end)

    %{
      client: client,
      connection: connection,
      context: context,
      opts: session_opts(context, %{mcp_client_ref: client})
    }
  end

  describe "start validation" do
    test "child_spec/1 starts a temporary session per endpoint", state do
      assert %{
               id: {Session, "test"},
               start: {Session, :start_link, ["test", @tools, opts]},
               restart: :temporary
             } = Session.child_spec({"test", @tools, state.opts})

      assert opts == state.opts
    end

    test "rejects invalid timeouts and filters before opening", state do
      for timeout <- [0, 120_001, :infinity] do
        assert {:error, %ValidationError{reason: :invalid_timeout}} =
                 Session.start_link("test", @tools, Keyword.put(state.opts, :timeout, timeout))
      end

      invalid = [
        {"test", []},
        {"test", %{}},
        {"test", %{"toolsListChanged" => "yes"}},
        {"test", %{"unknownChanged" => true}},
        {"test", %{"resourceSubscriptions" => [""]}},
        {"", @tools}
      ]

      for {endpoint_id, filter} <- invalid do
        assert {:error, %ValidationError{reason: :invalid_mcp_filter}} =
                 Session.start_link(endpoint_id, filter, state.opts)
      end

      assert {:error, %ValidationError{reason: :invalid_mcp_filter}} =
               Session.start_link("test", @tools, Keyword.put(state.opts, :subscriber, :name))
    end

    test "requires an integration context and credential lease", state do
      assert {:error, %AuthError{reason: :context_required}} =
               Session.start_link("test", @tools, Keyword.delete(state.opts, :context))

      assert {:error, %AuthError{reason: :context_required}} =
               Session.start_link("test", @tools, Keyword.delete(state.opts, :credential_lease))
    end

    test "requires a managed endpoint lease", state do
      Application.put_env(:jido_connect, :mcp_clients, %{"test" => {NonArborClient, :static}})
      opts = session_opts(state.context, %{})

      assert {:error, %ConfigError{key: :credential_lease}} = start_trapped("test", @tools, opts)
    end

    test "reports unknown endpoints from the session process", state do
      Application.put_env(:jido_connect, :mcp_clients, %{})
      opts = session_opts(state.context, %{})

      assert {:error, %ValidationError{reason: :unknown_mcp_endpoint, subject: "test"}} =
               start_trapped("test", @tools, opts)
    end

    test "closes a subscription opened after its endpoint lease was revoked", state do
      revoking =
        start_supervised!(
          {RevokingClient, observer: self(), connection: state.connection},
          id: make_ref()
        )

      opts = session_opts(state.context, %{mcp_client_ref: revoking})

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_revoked}} =
               start_trapped("test", @tools, opts)

      assert_receive {:subscription_closed, 1}
      assert [] = EndpointLeaseManager.ownership(state.connection)
    end

    test "requires an ArborMCP client and releases the endpoint lease", state do
      opts =
        session_opts(state.context, %{
          mcp_client_module: NonArborClient,
          mcp_client_ref: :non_arbor
        })

      assert {:error, %ConfigError{key: :mcp_client_module}} =
               start_trapped("test", @tools, opts)

      assert [%{active: 0}] = EndpointLeaseManager.ownership(state.connection)
    end
  end

  describe "active session events" do
    test "forwards list-changed events only for the selected kinds", state do
      filter = %{
        "resourcesListChanged" => true,
        "promptsListChanged" => true,
        "toolsListChanged" => false
      }

      {session, subscription} = start_session(state, filter)

      for method <- [
            "notifications/resources/list_changed",
            "notifications/prompts/list_changed",
            "notifications/tools/list_changed",
            "notifications/unknown"
          ] do
        send(session, {:ex_mcp_subscription, subscription, method, %{"n" => method}})
      end

      assert_receive {:jido_connect, :mcp, ^session, "notifications/resources/list_changed",
                      %{"n" => "notifications/resources/list_changed"}}

      assert_receive {:jido_connect, :mcp, ^session, "notifications/prompts/list_changed", _}
      assert %{status: :active} = Session.status(session)
      refute_received {:jido_connect, :mcp, ^session, "notifications/tools/list_changed", _}
      refute_received {:jido_connect, :mcp, ^session, "notifications/unknown", _}
    end

    test "keeps reporting reconnect results from its own listener", state do
      {session, subscription} = start_session(state, @tools)
      other = %{subscription | pid: self()}

      send(session, {:ex_mcp_notification_reconnected, other, %{failed: []}})
      send(session, {:ex_mcp_subscription_resync, subscription, :unknown_phase})
      send(session, {:ex_mcp_notification_closed, other, :closed})
      send(session, {:ex_mcp_subscription_closed, other, :closed})
      send(session, :unrelated_message)
      assert %{status: :active} = Session.status(session)
      refute_received {:jido_connect, :mcp, ^session, :status, _}

      send(session, {:ex_mcp_notification_reconnected, subscription, %{failed: []}})
      assert_receive {:jido_connect, :mcp, ^session, :status, :active}
    end

    test "stops when a reconnect fails to restore the listener", state do
      for result <- [%{failed: ["test://document"]}, :unexpected] do
        {session, subscription} = start_session(state, @tools)
        monitor = Process.monitor(session)

        send(session, {:ex_mcp_notification_reconnected, subscription, result})

        assert_receive {:jido_connect, :mcp, ^session, :status, :failed}
        assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
      end
    end

    test "stops when its legacy listener closes", state do
      {session, subscription} = start_session(state, @tools)
      monitor = Process.monitor(session)
      send(session, {:ex_mcp_notification_closed, subscription, :closed})
      assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
    end

    test "stops on a linked process exit", state do
      {session, _subscription} = start_session(state, @tools)
      monitor = Process.monitor(session)
      linked = spawn(fn -> :ok end)
      send(session, {:EXIT, linked, :shutdown})
      assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
    end

    test "forwards resync snapshots with failed reads replaced by a public error", state do
      {session, subscription} = start_session(state, @tools)

      acknowledged =
        Map.put(subscription.acknowledged_filter, "promptsListChanged", false)

      send(
        session,
        {:ex_mcp_subscription_resync, %{subscription | acknowledged_filter: acknowledged},
         {:complete, %{"tools" => {:ok, [%{"name" => "echo"}]}, "failed" => {:error, :boom}}}}
      )

      assert_receive {:jido_connect, :mcp, ^session, :resync, snapshot}

      assert snapshot["failed"] == "{:error, :request_failed}"
      assert snapshot["tools"] =~ ~r/\A\{:ok, \[/
      refute inspect(snapshot) =~ "boom"
    end

    test "stops when an acknowledged filter is unknown or missing", state do
      {session, subscription} = start_session(state, @tools)
      monitor = Process.monitor(session)

      unknown = %{subscription | acknowledged_filter: %{"taskIds" => ["task"]}}
      send(session, {:ex_mcp_subscription_resync, unknown, {:complete, %{}}})
      assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
      refute_received {:jido_connect, :mcp, ^session, :resync, _}

      {session, subscription} = start_session(state, @tools)
      monitor = Process.monitor(session)

      send(
        session,
        {:ex_mcp_subscription, %{pid: subscription.pid}, "notifications/tools/list_changed", %{}}
      )

      assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
      refute_received {:jido_connect, :mcp, ^session, "notifications/tools/list_changed", _}
    end

    test "stops instead of forwarding after the endpoint lease is revoked", state do
      messages = [
        fn subscription ->
          {:ex_mcp_subscription, subscription, "notifications/tools/list_changed", %{}}
        end,
        fn subscription -> {:ex_mcp_subscription_resync, subscription, :started} end,
        fn subscription ->
          {:ex_mcp_notification_reconnected, subscription, %{failed: []}}
        end
      ]

      for message <- messages do
        state = fresh_connection(state)
        {session, subscription} = start_session(state, @tools)
        monitor = Process.monitor(session)
        :ok = EndpointLeaseManager.revoke(state.connection)
        send(session, message.(subscription))
        assert_receive {:DOWN, ^monitor, :process, ^session, :normal}
        refute_received {:jido_connect, :mcp, ^session, _, _}
      end
    end

    test "format_status exposes only the endpoint id", state do
      {session, _subscription} = start_session(state, @tools)
      {:status, ^session, _module, items} = :sys.get_status(session)
      formatted = inspect(items)
      assert formatted =~ ~s(endpoint_id: "test")
      refute formatted =~ "token"
      refute formatted =~ "subscription"
    end
  end

  defp start_session(state, filter) do
    assert {:ok, session} = Session.start_link("test", filter, state.opts)
    {session, :sys.get_state(session).subscription}
  end

  defp fresh_connection(state) do
    connection = %{
      state.connection
      | id: "#{state.connection.id}-#{System.unique_integer([:positive])}"
    }

    on_exit(fn -> EndpointLeaseManager.force_stop(connection) end)
    context = %{state.context | connection: connection}

    %{
      state
      | connection: connection,
        context: context,
        opts: session_opts(context, %{mcp_client_ref: state.client})
    }
  end

  defp start_trapped(endpoint_id, filter, opts) do
    Task.async(fn ->
      Process.flag(:trap_exit, true)
      Session.start_link(endpoint_id, filter, opts)
    end)
    |> Task.await()
  end

  defp session_opts(context, fields) do
    lease =
      CredentialLease.from_connection!(context.connection, fields,
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        metadata: %{credential_version: 1}
      )

    [context: context, credential_lease: lease, policy: Policy]
  end
end
