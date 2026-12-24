defmodule Jido.Connect.MCP.EndpointIdentityTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.{Connection, Context, CredentialLease}
  alias Jido.Connect.Error.{AuthError, ConfigError, ValidationError}

  alias Jido.Connect.MCP.{
    EndpointLeaseManager,
    EndpointResolver,
    HostEndpoint,
    ScopeResolver,
    Tool,
    ToolResult
  }

  defmodule StaticClient do
    @behaviour Jido.Connect.MCP.Client

    def list_tools(_client, _opts), do: {:ok, %{"tools" => []}}
    def call_tool(_client, _name, _arguments, _opts), do: {:ok, %{"content" => []}}
  end

  setup do
    previous = Application.get_env(:jido_connect, :mcp_clients)

    on_exit(fn ->
      if is_nil(previous),
        do: Application.delete_env(:jido_connect, :mcp_clients),
        else: Application.put_env(:jido_connect, :mcp_clients, previous)
    end)

    :ok
  end

  describe "EndpointResolver" do
    test "rejects non-string endpoint ids with the invalid id reason" do
      assert {:error,
              %ValidationError{
                reason: :unknown_mcp_endpoint,
                subject: 42,
                details: %{mcp_reason: :invalid_endpoint_id}
              }} = EndpointResolver.resolve(42)

      assert {:error,
              %ValidationError{
                reason: :unknown_mcp_endpoint,
                subject: {:id},
                details: %{mcp_reason: :invalid_endpoint_id}
              }} = EndpointResolver.resolve_lease({:id}, [])
    end

    test "resolve_lease returns a legacy token for static keyword-list clients" do
      Application.put_env(:jido_connect, :mcp_clients,
        weather: {StaticClient, :weather_ref},
        "string-key": {StaticClient, :string_ref}
      )

      assert {:ok,
              %{
                endpoint_id: :weather,
                client_module: StaticClient,
                client_ref: :weather_ref,
                legacy?: true
              }} = EndpointResolver.resolve_lease(:weather, [])

      assert {:ok, :"string-key"} = EndpointResolver.resolve("string-key")

      assert {:ok, %{endpoint_id: :"string-key", client_ref: :string_ref, legacy?: true}} =
               EndpointResolver.resolve_lease("string-key")
    end

    test "ignores malformed static client configuration" do
      Application.put_env(:jido_connect, :mcp_clients, :not_a_collection)

      assert {:error, %ValidationError{details: %{mcp_reason: :unknown_endpoint}}} =
               EndpointResolver.resolve("weather")

      Application.put_env(:jido_connect, :mcp_clients, %{
        {:tuple, :key} => {StaticClient, :tuple_ref},
        "bad-entry" => nil
      })

      assert {:error, %ValidationError{details: %{mcp_reason: :unknown_endpoint}}} =
               EndpointResolver.resolve("tuple")

      assert {:error, %ValidationError{details: %{mcp_reason: :invalid_client_entry}}} =
               EndpointResolver.resolve("bad-entry")
    end

    test "uses static clients when the lease carries no MCP client fields" do
      Application.put_env(:jido_connect, :mcp_clients, %{"local" => {StaticClient, :local_ref}})
      {context, _lease} = host_context("resolver-static")

      lease =
        CredentialLease.new!(%{
          connection_id: "resolver-static",
          expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
          fields: %{}
        })

      assert {:ok, %{legacy?: true, client_ref: :local_ref}} =
               EndpointResolver.resolve_lease("local", context: context, credential_lease: lease)
    end
  end

  describe "HostEndpoint.resolve/3" do
    test "returns the public id and the internal endpoint id" do
      {context, lease} = host_context("host-endpoint-resolve")
      on_exit(fn -> EndpointLeaseManager.force_stop(context.connection) end)

      assert {:ok, "local", internal_id} =
               HostEndpoint.resolve(:local, context.connection, lease)

      assert internal_id == HostEndpoint.internal_id(context.connection)
      assert internal_id =~ ~r/\Ajido-connect:[0-9a-f]{32}\z/

      assert [%{active: 0, endpoint_id: ^internal_id}] =
               EndpointLeaseManager.ownership(context.connection)
    end

    test "trims the requested id and falls back to the connection id" do
      {context, lease} =
        host_context("host-endpoint-fallback", metadata: %{connection_revision: 1})

      on_exit(fn -> EndpointLeaseManager.force_stop(context.connection) end)

      assert {:ok, "host-endpoint-fallback", _source} =
               HostEndpoint.endpoint(" host-endpoint-fallback ", context.connection, lease)
    end

    test "rejects blank and non-string requested ids" do
      {context, lease} = host_context("host-endpoint-invalid")

      for requested <- ["  ", 123] do
        assert {:error, %ValidationError{reason: :invalid_mcp_endpoint}} =
                 HostEndpoint.endpoint(requested, context.connection, lease)
      end
    end

    test "requires the connection to declare an endpoint id" do
      {context, lease} =
        host_context("host-endpoint-undeclared",
          metadata: %{mcp_endpoint_id: " ", connection_revision: 1}
        )

      assert {:error, %ConfigError{key: :mcp_endpoint_id}} =
               HostEndpoint.endpoint("local", context.connection, lease)
    end

    test "reports a mismatch with the requested id but no credential" do
      {context, lease} = host_context("host-endpoint-mismatch")

      assert {:error,
              %AuthError{
                reason: :mcp_endpoint_connection_mismatch,
                connection_id: "host-endpoint-mismatch",
                details: %{requested_endpoint_id: "other"}
              }} = HostEndpoint.resolve("other", context.connection, lease)
    end

    test "internal ids differ by tenant for the same connection id" do
      {context, _lease} = host_context("same-id")
      other = %{context.connection | tenant_id: "tenant_2"}
      refute HostEndpoint.internal_id(context.connection) == HostEndpoint.internal_id(other)
    end
  end

  describe "ScopeResolver.required_scopes/3" do
    test "derives endpoint and tool scopes without a connection" do
      operation = %{id: "mcp.tool.call", scopes: ["mcp:tools:call"]}

      assert {:ok, ["mcp:tools:call", "mcp:endpoint:local", "mcp:tool:echo"]} =
               ScopeResolver.required_scopes(
                 operation,
                 %{endpoint_id: "local", tool_name: "echo"},
                 nil
               )
    end

    test "uses wildcard scopes the connection already grants" do
      {context, _lease} =
        host_context("scope-wildcards", scopes: ["mcp:endpoint:*", "mcp:tool:*"])

      assert {:ok, ["mcp:endpoint:*", "mcp:tool:*"]} =
               ScopeResolver.required_scopes(
                 %{action_id: "mcp.tool.call"},
                 %{endpoint_id: "local", tool_name: "echo"},
                 context.connection
               )
    end

    test "derives resource and prompt scopes for completions" do
      operation = %{id: "mcp.completion.complete", scopes: ["mcp:completion:complete"]}
      argument = %{"name" => "text", "value" => "x"}

      assert {:ok, ["mcp:completion:complete", "mcp:resource:test://doc"]} =
               ScopeResolver.required_scopes(
                 operation,
                 %{ref: %{"type" => "ref/resource", "uri" => "test://doc"}, argument: argument},
                 nil
               )

      assert {:ok, ["mcp:completion:complete", "mcp:prompt:review"]} =
               ScopeResolver.required_scopes(
                 operation,
                 %{ref: %{type: "ref/prompt", name: "review"}, argument: argument},
                 nil
               )
    end

    test "rejects invalid completion references and arguments" do
      operation = %{id: "mcp.completion.complete"}

      invalid_inputs = [
        %{
          ref: %{"type" => "ref/other", "name" => "x"},
          argument: %{"name" => "a", "value" => "b"}
        },
        %{
          ref: %{"type" => "ref/prompt", "name" => ""},
          argument: %{"name" => "a", "value" => "b"}
        },
        %{ref: %{"type" => "ref/prompt", "name" => "x"}, argument: %{"name" => "a"}},
        %{ref: "ref/prompt", argument: %{}},
        %{}
      ]

      for input <- invalid_inputs do
        assert {:error, %ValidationError{reason: :invalid_mcp_completion}} =
                 ScopeResolver.required_scopes(operation, input, nil),
               "expected #{inspect(input)} to be rejected"
      end
    end

    test "ignores completion refs of other operations" do
      assert {:ok, ["mcp:endpoint:local"]} =
               ScopeResolver.required_scopes(
                 %{trigger_id: "mcp.other"},
                 %{endpoint_id: "local", ref: %{"type" => "ref/other"}},
                 nil
               )

      assert {:ok, []} = ScopeResolver.required_scopes(%{}, %{ref: "plain"}, nil)
    end
  end

  describe "Tool and ToolResult" do
    test "build structs through their schemas" do
      assert %Zoi.Types.Struct{} = Tool.schema()

      assert {:ok, %Tool{name: "echo", input_schema: %{}, schema_hash: ""}} =
               Tool.new(%{name: "echo"})

      assert {:error, [_ | _]} = Tool.new(%{name: 1})

      assert %Zoi.Types.Struct{} = ToolResult.schema()

      assert {:ok, %ToolResult{content: [], is_error?: false}} =
               ToolResult.new(%{endpoint_id: "local", tool_name: "echo"})

      assert {:error, [_ | _]} = ToolResult.new(%{endpoint_id: "local"})
    end

    test "normalize raw MCP data" do
      tool = Tool.from_mcp(%{"name" => "echo", "inputSchema" => %{"type" => "object"}})
      assert tool.schema_hash == Tool.schema_hash(%{"type" => "object"})
      refute tool.schema_hash == Tool.schema_hash(%{"type" => "string"})

      assert %{
               endpoint_id: "local",
               tool_name: "echo",
               is_error?: true,
               content: [%{"type" => "text"}]
             } =
               :local
               |> ToolResult.from_mcp("echo", %{
                 "isError" => true,
                 "content" => [%{"type" => "text"}]
               })
               |> ToolResult.to_map()
    end
  end

  defp host_context(connection_id, opts \\ []) do
    connection =
      Connection.new!(%{
        id: connection_id,
        provider: :mcp,
        profile: :endpoint,
        tenant_id: "tenant_1",
        owner_type: :tenant,
        owner_id: "tenant_1",
        status: :connected,
        scopes: Keyword.get(opts, :scopes, []),
        metadata:
          Keyword.get(opts, :metadata, %{mcp_endpoint_id: "local", connection_revision: 1})
      })

    context =
      Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    lease =
      CredentialLease.from_connection!(
        connection,
        %{mcp_client_module: StaticClient, mcp_client_ref: {:host, connection_id}},
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        metadata: %{credential_version: 1}
      )

    {context, lease}
  end
end
