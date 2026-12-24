defmodule Jido.Connect.MCP.ClientSourceTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.CredentialLease
  alias Jido.Connect.Error.ConfigError
  alias Jido.Connect.MCP.{ArborMCPClient, ClientSource, Endpoint}

  defmodule HostClient do
    @behaviour Jido.Connect.MCP.Client

    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}
  end

  defmodule OwnedClient do
    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}

    def start_client(%Endpoint{client_options: client_options}) do
      case Keyword.fetch(client_options, :start) do
        {:ok, result} -> result
        :error -> {:ok, :started_ref}
      end
    end

    def stop_client(ref) do
      send(self(), {:stopped, ref})
      :ok
    end
  end

  @endpoint_attrs %{transport: {:stdio, command: "echo"}, client_info: %{name: "source-test"}}

  describe "static/2" do
    test "builds host-owned sources from tuples, maps, keyword lists, and bare refs" do
      assert {:ok, %ClientSource{module: HostClient, ref: :tuple_ref, ownership: :host}} =
               ClientSource.static({HostClient, :tuple_ref}, "id")

      assert {:ok, %ClientSource{module: HostClient, ref: :map_ref, endpoint: nil}} =
               ClientSource.static(%{client_module: HostClient, client_ref: :map_ref}, "id")

      assert {:ok, %ClientSource{module: HostClient, ref: :string_ref}} =
               ClientSource.static(%{"module" => HostClient, "ref" => :string_ref}, "id")

      assert {:ok, %ClientSource{module: HostClient, ref: :keyword_ref}} =
               ClientSource.static([module: HostClient, ref: :keyword_ref], "id")

      assert {:ok, %ClientSource{module: ArborMCPClient, ref: :bare_ref, ownership: :host}} =
               ClientSource.static(:bare_ref, "id")
    end

    test "rejects entries without a valid module or reference" do
      assert {:error, :invalid_client_entry} = ClientSource.static(nil, "id")
      assert {:error, :invalid_client_entry} = ClientSource.static(%{module: HostClient}, "id")

      assert {:error, :invalid_client_entry} =
               ClientSource.static(%{module: HostClient, ref: nil}, "id")

      assert {:error, :invalid_client_entry} =
               ClientSource.static(%{module: String, ref: :ref}, "id")

      assert {:error, :invalid_client_entry} =
               ClientSource.static({"not a module", :ref}, "id")

      assert {:error, :invalid_client_entry} = ClientSource.static([:not_keyword], "id")
    end
  end

  describe "from_lease/2" do
    test "uses a host client reference with an optional endpoint" do
      assert {:ok, source} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{
                   mcp_client_module: HostClient,
                   mcp_client_ref: :host_ref,
                   mcp_endpoint: @endpoint_attrs
                 })
               )

      assert %ClientSource{module: HostClient, ref: :host_ref, ownership: :host} = source
      assert %Endpoint{id: "internal"} = source.endpoint

      assert {:ok, %ClientSource{endpoint: nil, ownership: :host}} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{mcp_client: HostClient, mcp_client_ref: :host_ref})
               )
    end

    test "uses the lease endpoint struct under the requested id" do
      {:ok, endpoint} = Endpoint.new("original", @endpoint_attrs)

      assert {:ok, %ClientSource{module: ArborMCPClient, ref: nil, ownership: :connect} = source} =
               ClientSource.from_lease("internal", lease(%{mcp_endpoint: endpoint}))

      assert source.endpoint == %{endpoint | id: "internal"}
    end

    test "rejects a nil host reference" do
      assert {:error, %ConfigError{key: :mcp_client_ref}} =
               ClientSource.from_lease("internal", lease(%{mcp_client_ref: nil}))
    end

    test "rejects an invalid endpoint with only its reason kind" do
      bad_endpoint = %{transport: {:websocket, url: "wss://secret"}, client_info: %{name: "x"}}

      assert {:error, %ConfigError{key: :mcp_endpoint, details: %{reason: :invalid_transport}}} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{mcp_client_ref: :host_ref, mcp_endpoint: bad_endpoint})
               )

      assert {:error, %ConfigError{key: :mcp_endpoint, details: %{reason: :invalid_transport}}} =
               ClientSource.from_lease("internal", lease(%{mcp_endpoint: bad_endpoint}))
    end

    test "requires a reference or endpoint" do
      assert {:error, %ConfigError{key: :mcp_client_ref}} =
               ClientSource.from_lease("internal", lease(%{}))
    end

    test "a custom module without a reference cannot own an endpoint" do
      assert {:error, %ConfigError{key: :mcp_endpoint}} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{mcp_client_module: HostClient, mcp_endpoint: @endpoint_attrs})
               )
    end

    test "rejects modules that do not implement the client contract" do
      assert {:error, %ConfigError{key: :mcp_client_module}} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{mcp_client_module: String, mcp_client_ref: :ref})
               )

      assert {:error, %ConfigError{key: :mcp_client_module}} =
               ClientSource.from_lease(
                 "internal",
                 lease(%{mcp_client_module: "HostClient", mcp_client_ref: :ref})
               )
    end
  end

  describe "start/1 and stop/3" do
    test "host-owned sources start without owning the client" do
      source = %ClientSource{module: HostClient, ref: :host_ref, ownership: :host}
      assert {:ok, HostClient, :host_ref, false} = ClientSource.start(source)
      assert :ok = ClientSource.stop(OwnedClient, :host_ref, false)
      refute_received {:stopped, _}
    end

    test "connect-owned sources start and stop through the module" do
      {:ok, endpoint} = Endpoint.new("internal", @endpoint_attrs)
      source = %ClientSource{module: OwnedClient, endpoint: endpoint, ownership: :connect}

      assert {:ok, OwnedClient, :started_ref, true} = ClientSource.start(source)
      assert :ok = ClientSource.stop(OwnedClient, :started_ref, true)
      assert_received {:stopped, :started_ref}

      failing = %{source | endpoint: %{endpoint | client_options: [start: {:error, :boom}]}}
      assert {:error, :boom} = ClientSource.start(failing)
    end
  end

  describe "fingerprint/1" do
    test "is stable for equal sources and changes with the endpoint identity" do
      {:ok, endpoint} = Endpoint.new("internal", @endpoint_attrs)
      source = %ClientSource{module: ArborMCPClient, endpoint: endpoint, ownership: :connect}

      fingerprint = ClientSource.fingerprint(source)
      assert fingerprint =~ ~r/\A[0-9a-f]{64}\z/
      assert fingerprint == ClientSource.fingerprint(%{source | ref: :ignored})

      refute fingerprint ==
               ClientSource.fingerprint(%{
                 source
                 | endpoint: %{endpoint | timeouts: %{request_ms: 1}}
               })

      refute fingerprint == ClientSource.fingerprint(%{source | endpoint: nil})
    end
  end

  defp lease(fields) do
    CredentialLease.new!(%{
      connection_id: "client-source",
      expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
      fields: fields
    })
  end
end
