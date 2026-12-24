defmodule Jido.Connect.MCP.ArborMCPClientErrorsTest do
  use ExUnit.Case, async: false

  @moduletag :capture_log

  alias Arbor.MCP.Error, as: ArborError
  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.MCP.{ArborMCPClient, ClientSupervisor, Endpoint}

  defmodule StubClient do
    @moduledoc false
    use GenServer

    def start_link(replies), do: GenServer.start_link(__MODULE__, replies)

    @impl true
    def init(replies), do: {:ok, replies}

    @impl true
    def handle_call(:get_status, _from, replies), do: {:reply, replies.status, replies}

    def handle_call(message, _from, replies) when is_tuple(message),
      do: {:reply, Map.get(replies, elem(message, 0), {:error, :unexpected}), replies}
  end

  describe "status/2 error mapping" do
    test "keeps only public status fields" do
      client =
        stub(
          {:ok,
           %{
             connection_status: :ready,
             protocol_version: "2025-06-18",
             server_info: %{"name" => "stub"},
             server_capabilities: %{"tools" => %{}},
             transport_state: %{headers: [{"authorization", "secret"}]}
           }}
        )

      assert {:ok, status} = ArborMCPClient.status(client, timeout: 1_000)

      assert status == %{
               "connection_status" => :ready,
               "protocol_version" => "2025-06-18",
               "server_info" => %{"name" => "stub"},
               "server_capabilities" => %{"tools" => %{}}
             }
    end

    test "maps transport errors to safe reasons" do
      assert_status_error(
        %ArborError.TransportError{reason: :outcome_unknown, details: %{body: "secret"}},
        %{reason: :outcome_unknown, details: %{delivery: :unknown}}
      )

      for reason <- [:closed, :timeout, :not_connected] do
        assert_status_error(%ArborError.TransportError{reason: reason}, %{
          reason: reason,
          details: %{}
        })
      end

      assert_status_error(
        %ArborError.TransportError{reason: {:tls, "secret"}},
        %{reason: :transport_error, details: %{}}
      )
    end

    test "maps protocol error codes" do
      expected = [
        {-32_700, :parse_error},
        {-32_600, :invalid_request},
        {-32_601, :method_not_found},
        {-32_602, :invalid_params},
        {-32_000, :protocol_error}
      ]

      for {code, reason} <- expected do
        assert_status_error(%ArborError.ProtocolError{code: code, message: "secret"}, %{
          reason: reason,
          details: %{code: code}
        })
      end

      assert_status_error(%ArborError.ProtocolError{code: "bad"}, %{
        reason: :protocol_error,
        details: %{}
      })

      assert_status_error(%ArborError{code: -32_601, message: "secret"}, %{
        reason: :method_not_found,
        details: %{code: -32_601}
      })

      assert_status_error(%{"code" => -32_602, "message" => "secret"}, %{
        reason: :invalid_params,
        details: %{code: -32_602}
      })
    end

    test "maps validation, tool, and resource errors without their values" do
      assert_status_error(%ArborError.ValidationError{field: :uri, value: "secret"}, %{
        reason: :invalid_params,
        details: %{field: :uri}
      })

      assert_status_error(%ArborError.ValidationError{field: ["nested"], value: "secret"}, %{
        reason: :invalid_params,
        details: %{field: :request}
      })

      assert_status_error(%ArborError.ToolError{tool_name: "echo", arguments: %{"a" => 1}}, %{
        reason: :tool_error,
        details: %{}
      })

      assert_status_error(%ArborError.ResourceError{uri: "test://secret"}, %{
        reason: :protocol_error,
        details: %{}
      })
    end

    test "maps simple and unknown reasons" do
      for reason <- [:timeout, :cancelled, :not_connected] do
        assert_status_error(reason, %{reason: reason, details: %{}})
      end

      assert_status_error({:invalid_request_option, "cursor"}, %{
        reason: :invalid_params,
        details: %{field: "cursor"}
      })

      assert_status_error("secret failure", %{reason: :request_failed, details: %{}})
    end

    test "reports a malformed successful reply as an invalid response" do
      for reply <- [{:ok, "not a map"}, :unexpected] do
        assert {:error, %{reason: :invalid_response, details: %{}}} =
                 ArborMCPClient.status(stub(reply), timeout: 1_000)
      end
    end

    test "rejects invalid clients" do
      assert {:error, %{reason: :request_failed, details: %{}}} =
               ArborMCPClient.status(123, [])
    end
  end

  describe "notification subscriptions" do
    test "map rejected and failed subscriptions to one public error" do
      listener_rejected = stub_client(%{register_notification_listener: {:error, :denied}})

      assert {:error, %ProviderError{reason: :subscription_failed, provider: :mcp}} =
               ArborMCPClient.open_notifications(
                 listener_rejected,
                 %{"toolsListChanged" => true},
                 timeout: 100
               )

      modern_rejected =
        stub_client(%{
          register_notification_listener: {:error, :use_listen},
          open_subscription: {:error, :denied}
        })

      assert {:error, %ProviderError{reason: :subscription_failed}} =
               ArborMCPClient.open_notifications(
                 modern_rejected,
                 %{"toolsListChanged" => true},
                 timeout: 100
               )
    end

    test "map invalid and stopped clients to one public error" do
      {:ok, stopped} = GenServer.start(StubClient, %{})
      :ok = GenServer.stop(stopped)

      for client <- [123, stopped] do
        assert {:error, %ProviderError{reason: :subscription_failed}} =
                 ArborMCPClient.open_notifications(client, %{"toolsListChanged" => true},
                   timeout: 100
                 )

        assert {:error, %ProviderError{reason: :subscription_failed}} =
                 ArborMCPClient.listen(client, %{"toolsListChanged" => true}, timeout: 100)
      end
    end
  end

  describe "start_client/1" do
    test "starts clients under the application client supervisor" do
      supervisor = Process.whereis(ClientSupervisor)
      assert is_pid(supervisor)
      assert {:error, {:already_started, ^supervisor}} = ClientSupervisor.start_link()
    end

    test "returns sanitized errors for invalid options and failed starts" do
      assert {:error, {:protected_client_option, :name}} =
               ArborMCPClient.start_client(
                 endpoint({:stdio, command: "echo"}, client_options: [name: :registered])
               )

      dead = spawn(fn -> :ok end)
      monitor = Process.monitor(dead)
      assert_receive {:DOWN, ^monitor, :process, ^dead, _}

      assert {:error, {:invalid_transport_options, :server}} =
               ArborMCPClient.start_client(endpoint({:beam, server: dead}))

      not_a_server = spawn(fn -> Process.sleep(:infinity) end)
      on_exit(fn -> Process.exit(not_a_server, :kill) end)

      assert {:error, :client_start_failed} =
               ArborMCPClient.start_client(endpoint({:beam, server: not_a_server}))
    end
  end

  defp assert_status_error(reply, expected) do
    assert {:error, ^expected} = ArborMCPClient.status(stub({:error, reply}), timeout: 1_000)
  end

  defp stub(status), do: stub_client(%{status: status})

  defp stub_client(replies) do
    start_supervised!({StubClient, replies}, id: make_ref())
  end

  defp endpoint(transport, opts \\ []) do
    {:ok, endpoint} =
      Endpoint.new("errors", %{
        transport: transport,
        client_info: %{name: "jido-connect-errors"},
        timeouts: %{request_ms: 200},
        client_options: Keyword.get(opts, :client_options, [])
      })

    endpoint
  end
end
