defmodule Jido.Connect.MCP.RuntimeErrorsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.{Connection, Context, CredentialLease}
  alias Jido.Connect.Error.{AuthError, ProviderError, ValidationError}
  alias Jido.Connect.MCP.{EndpointLeaseManager, Runtime, Tool}

  @object_schema %{"type" => "object", "properties" => %{"text" => %{"type" => "string"}}}

  defmodule ScriptedClient do
    @moduledoc false
    @behaviour Jido.Connect.MCP.Client

    @object_schema %{"type" => "object", "properties" => %{"text" => %{"type" => "string"}}}

    def list_tools(:no_tools, _opts), do: {:ok, %{"tools" => []}}

    def list_tools(:looping_cursor, _opts),
      do: {:ok, %{"tools" => [], "nextCursor" => "same"}}

    def list_tools(:numeric_cursor, _opts), do: {:ok, %{"tools" => [], "nextCursor" => 7}}

    def list_tools(:paged, opts) do
      if opts[:cursor] == "next",
        do: {:ok, %{"tools" => [tool(@object_schema)]}},
        else: {:ok, %{"tools" => [tool(@object_schema)], "nextCursor" => "next"}}
    end

    def list_tools({:schema, schema}, _opts), do: {:ok, %{"tools" => [tool(schema)]}}
    def list_tools({:raw, response}, _opts), do: response
    def list_tools(:exits, _opts), do: exit(:client_gone)
    def list_tools(:throws, _opts), do: throw(:client_threw)

    def list_tools({:agent, agent}, _opts),
      do: {:ok, %{"tools" => [tool(Agent.get(agent, & &1))]}}

    def call_tool({:raw, response}, "echo", _arguments, _opts), do: response

    def call_tool(_ref, "echo", %{"text" => text}, opts) do
      send(self(), {:called, opts})
      {:ok, %{"content" => [%{"type" => "text", "text" => text}]}}
    end

    def read_resource(_ref, uri, opts) do
      send(self(), {:read_resource, uri, opts})
      {:ok, %{"contents" => "not a list"}}
    end

    def ping(_ref, opts) do
      send(self(), {:ping, opts})
      {:ok, %{}}
    end

    defp tool(schema), do: %{"name" => "echo", "inputSchema" => schema}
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

  describe "schema verification" do
    test "rejects a tool that is not listed by the endpoint" do
      register!(:no_tools)

      assert {:error,
              %ValidationError{
                reason: :unknown_mcp_tool,
                subject: "echo"
              }} = call(%{expected_schema_hash: Tool.schema_hash(@object_schema)})

      refute_received {:called, _}
    end

    test "rejects a changed schema hash with both hashes" do
      register!({:schema, %{"type" => "object"}})
      expected = Tool.schema_hash(@object_schema)
      actual = Tool.schema_hash(%{"type" => "object"})

      assert {:error,
              %ValidationError{
                reason: :mcp_tool_schema_changed,
                subject: "echo",
                details: %{expected_schema_hash: ^expected, actual_schema_hash: ^actual}
              }} = call(%{expected_schema_hash: expected})

      refute_received {:called, _}
    end

    test "accepts a compatible provider schema without a pinned hash" do
      register!(
        {:schema, put_in(@object_schema, ["properties", "extra"], %{"type" => "integer"})}
      )

      assert {:ok, %{result: %{content: [%{"text" => "hi"}], is_error?: false}}} =
               call(%{required_schema: @object_schema})

      assert_received {:called, [timeout: 500]}
    end

    test "rejects an incompatible provider schema with schema hashes only" do
      narrowed = %{
        "type" => "object",
        "properties" => %{"text" => %{"type" => "integer"}}
      }

      register!({:schema, narrowed})

      required_hash = Tool.schema_hash(@object_schema)
      actual_hash = Tool.schema_hash(narrowed)

      assert {:error,
              %ValidationError{
                reason: :mcp_tool_schema_changed,
                details: %{required_schema_hash: ^required_hash, actual_schema_hash: ^actual_hash}
              }} = call(%{required_schema: @object_schema})
    end

    test "rejects repeated or non-string cursors while looking for a tool" do
      for ref <- [:looping_cursor, :numeric_cursor] do
        register!(ref)

        assert {:error, %ProviderError{reason: :invalid_response, details: %{response: "map"}}} =
                 call(%{expected_schema_hash: Tool.schema_hash(@object_schema)})
      end
    end

    test "finds a tool on the first page even when more pages exist" do
      register!(:paged)

      assert {:ok, %{result: %{tool_name: "echo"}}} =
               call(%{expected_schema_hash: Tool.schema_hash(@object_schema)})
    end
  end

  describe "client responses" do
    test "describe invalid response shapes by kind only" do
      expectations = [
        {{:ok, ["secret"]}, "tuple"},
        {"secret", "binary"},
        {["secret"], "list"},
        {1.5, "term"},
        {{:ok, %{"tools" => "secret"}}, "map"}
      ]

      for {response, kind} <- expectations do
        register!({:raw, response})

        assert {:error, %ProviderError{reason: :invalid_response, details: %{response: ^kind}}} =
                 Runtime.list_tools(%{endpoint_id: "scripted"}, %{})
      end
    end

    test "normalize client errors with safe details only" do
      long = String.duplicate("x", 129)

      register!(
        {:raw,
         {:error,
          %{
            "type" => "rate_limited",
            "details" => %{
              "code" => 429,
              "field" => long,
              "delivery" => "not_sent",
              "token" => "secret"
            }
          }}}
      )

      assert {:error, %ProviderError{provider: :mcp, reason: "rate_limited", details: details}} =
               call(%{})

      assert details == %{code: 429, delivery: "not_sent"}

      register!({:raw, {:error, %{reason: :busy, details: "not a map"}}})
      assert {:error, %ProviderError{reason: :busy, details: %{}}} = call(%{})

      register!({:raw, {:error, %{}}})
      assert {:error, %ProviderError{reason: :mcp_error}} = call(%{})

      register!({:raw, {:error, {:closed, "secret"}}})

      assert {:error, %ProviderError{reason: :mcp_error, details: %{error: "tuple"}}} =
               call(%{})
    end

    test "classify client exits and throws" do
      for ref <- [:exits, :throws] do
        register!(ref)

        assert {:error,
                %ProviderError{
                  reason: :client_exit,
                  details: %{module: ScriptedClient, function: :list_tools}
                }} = Runtime.list_tools(%{endpoint_id: "scripted"}, %{})
      end
    end

    test "returns the next cursor from a tool page" do
      register!(:looping_cursor)

      assert {:ok, %{endpoint_id: "scripted", tools: [], next_cursor: "same"}} =
               Runtime.list_tools(%{endpoint_id: "scripted"}, %{})
    end

    test "passes read arguments and validates entry lists" do
      register!(:reader)

      assert {:error, %ProviderError{reason: :invalid_response}} =
               Runtime.read_operation(
                 :read_resource,
                 %{endpoint_id: "scripted", uri: "test://doc", cursor: "c1"},
                 %{}
               )

      assert_received {:read_resource, "test://doc", [cursor: "c1"]}

      assert {:ok, %{endpoint_id: "scripted", result: %{}}} =
               Runtime.read_operation(:ping, %{endpoint_id: "scripted", timeout: 50}, %{})

      assert_received {:ping, [timeout: 50]}
    end

    test "typed reads without a timeout pass empty options" do
      register!({:schema, @object_schema})

      assert {:ok, %{result: %{content: [%{"text" => "hi"}]}}} =
               Runtime.call_typed_tool(
                 %{endpoint_id: "scripted", tool_name: "echo", arguments: %{"text" => "hi"}},
                 %{},
                 mutation?: false
               )

      assert_received {:called, []}
    end
  end

  describe "managed endpoint schema binding" do
    test "a generation keeps the first observed schema hash" do
      {:ok, agent} = Agent.start_link(fn -> @object_schema end)
      {opts, connection} = managed_opts("runtime-binding", {:agent, agent})
      on_exit(fn -> EndpointLeaseManager.force_stop(connection) end)

      input = %{
        endpoint_id: "local",
        tool_name: "echo",
        arguments: %{"text" => "hi"},
        required_schema: %{"type" => "object"}
      }

      assert {:ok, _} = Runtime.call_typed_tool(input, opts, mutation?: false)

      changed = put_in(@object_schema, ["properties", "extra"], %{"type" => "string"})
      :ok = Agent.update(agent, fn _ -> changed end)
      first_hash = Tool.schema_hash(@object_schema)
      changed_hash = Tool.schema_hash(changed)

      assert {:error,
              %ValidationError{
                reason: :mcp_tool_schema_changed,
                subject: "echo",
                details: %{expected_schema_hash: ^first_hash, actual_schema_hash: ^changed_hash}
              }} = Runtime.call_typed_tool(input, opts, mutation?: false)

      assert [%{active: 0, status: :active}] = EndpointLeaseManager.ownership(connection)
    end

    test "a revoked endpoint rejects calls before the client is used" do
      {opts, connection} = managed_opts("runtime-revoked", {:schema, @object_schema})
      :ok = EndpointLeaseManager.fence(connection, connection_revision: 2, credential_version: 1)

      assert {:error, %AuthError{reason: :mcp_endpoint_lease_stale}} =
               Runtime.list_tools(%{endpoint_id: "local"}, opts)
    end
  end

  defp call(extra) do
    Runtime.call_typed_tool(
      Map.merge(
        %{endpoint_id: "scripted", tool_name: "echo", arguments: %{"text" => "hi"}, timeout: 500},
        extra
      ),
      %{},
      mutation?: false
    )
  end

  defp register!(ref) do
    Application.put_env(:jido_connect, :mcp_clients, %{"scripted" => {ScriptedClient, ref}})
  end

  defp managed_opts(connection_id, ref) do
    connection =
      Connection.new!(%{
        id: "#{connection_id}-#{System.unique_integer([:positive])}",
        provider: :mcp,
        profile: :endpoint,
        tenant_id: "tenant_1",
        owner_type: :tenant,
        owner_id: "tenant_1",
        status: :connected,
        metadata: %{mcp_endpoint_id: "local", connection_revision: 1}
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
        %{mcp_client_module: ScriptedClient, mcp_client_ref: ref},
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        metadata: %{credential_version: 1}
      )

    {%{context: context, credential_lease: lease}, connection}
  end
end
