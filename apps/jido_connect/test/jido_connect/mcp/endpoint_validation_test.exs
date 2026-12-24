defmodule Jido.Connect.MCP.EndpointValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MCP.Endpoint

  @client_info %{name: "endpoint-validation-test"}

  describe "new/2 endpoint ids" do
    test "accepts atom ids and keyword attributes with defaults" do
      assert {:ok, endpoint} =
               Endpoint.new(:local,
                 transport: {:stdio, command: "echo"},
                 client_info: @client_info
               )

      assert endpoint.id == :local
      assert endpoint.transport == {:stdio, [command: "echo"]}
      assert endpoint.client_info == %{"name" => "endpoint-validation-test", "version" => "1.0.0"}
      assert endpoint.protocol_version == "2025-06-18"
      assert endpoint.capabilities == %{}
      assert endpoint.timeouts == %{request_ms: 30_000}
      assert endpoint.client_options == []
    end

    test "rejects non-keyword lists, non-map attributes, and invalid id types" do
      assert {:error, {:invalid_endpoint_id, :id}} = Endpoint.new("local", [:not_keyword])
      assert {:error, {:invalid_endpoint_id, :id}} = Endpoint.new("local", "attrs")
      assert {:error, {:invalid_endpoint_id, :id}} = Endpoint.new(123, %{})
    end

    test "rejects empty, padded, control-character, oversized, and invalid UTF-8 ids" do
      for id <- [
            "",
            " local",
            "local ",
            "lo\ncal",
            "lo\x7Fcal",
            String.duplicate("a", 256),
            <<0xFF>>
          ] do
        assert {:error, {:invalid_endpoint_id, :id}} = Endpoint.new(id, valid_attrs()),
               "expected #{inspect(id)} to be rejected"
      end

      assert {:ok, %Endpoint{id: id}} = Endpoint.new(String.duplicate("a", 255), valid_attrs())
      assert byte_size(id) == 255
    end
  end

  describe "new/2 attribute validation" do
    test "accepts the arbor_mcp backend marker as an atom or string key" do
      assert {:ok, _} = Endpoint.new("local", Map.put(valid_attrs(), :backend, :arbor_mcp))
      assert {:ok, _} = Endpoint.new("local", Map.put(valid_attrs(), "backend", "arbor_mcp"))
    end

    test "rejects other backends by kind" do
      assert {:error, {:unsupported_backend, :ex_mcp, :arbor_mcp}} =
               Endpoint.new("local", Map.put(valid_attrs(), :backend, :ex_mcp))

      assert {:error, {:unsupported_backend, :custom, :arbor_mcp}} =
               Endpoint.new("local", Map.put(valid_attrs(), :backend, {:custom, "secret"}))

      assert {:error, {:unsupported_backend, :invalid, :arbor_mcp}} =
               Endpoint.new("local", Map.put(valid_attrs(), :backend, "other"))
    end

    test "rejects invalid client options" do
      assert {:error, {:invalid_client_options, :options}} =
               Endpoint.new("local", Map.put(valid_attrs(), :client_options, [:bad]))

      assert {:error, {:invalid_client_options, :options}} =
               Endpoint.new("local", Map.put(valid_attrs(), :client_options, %{a: 1}))
    end

    test "rejects missing, unknown, and malformed transports" do
      assert {:error, {:invalid_transport, nil}} =
               Endpoint.new("local", Map.delete(valid_attrs(), :transport))

      assert {:error, {:invalid_transport, :websocket}} =
               Endpoint.new("local", %{valid_attrs() | transport: {:websocket, []}})

      assert {:error, {:invalid_transport, :invalid}} =
               Endpoint.new("local", %{valid_attrs() | transport: "stdio"})

      assert {:error, {:unsupported_transport, :sse, :arbor_mcp}} =
               Endpoint.new("local", %{valid_attrs() | transport: {:sse, url: "https://x.test"}})

      assert {:error, {:invalid_transport_options, :options}} =
               Endpoint.new("local", %{valid_attrs() | transport: {:stdio, "echo"}})

      assert {:error, {:invalid_transport_options, :options}} =
               Endpoint.new("local", %{valid_attrs() | transport: {:beam, [:server]}})
    end

    test "maps the shell transport to stdio" do
      assert {:ok, endpoint} =
               Endpoint.new("local", %{valid_attrs() | transport: {:shell, command: "echo"}})

      assert endpoint.transport == {:stdio, [command: "echo"]}
    end

    test "rejects invalid client info" do
      assert {:error, {:invalid_client_info, :name}} =
               Endpoint.new("local", %{valid_attrs() | client_info: %{name: ""}})

      assert {:error, {:invalid_client_info, :name}} =
               Endpoint.new("local", %{valid_attrs() | client_info: %{version: "1"}})

      assert {:error, {:invalid_client_info, :name}} =
               Endpoint.new("local", %{valid_attrs() | client_info: "client"})

      assert {:ok, endpoint} =
               Endpoint.new("local", %{
                 valid_attrs()
                 | client_info: %{"name" => "named", "version" => 2}
               })

      assert endpoint.client_info == %{"name" => "named", "version" => "2"}
    end

    test "rejects invalid protocol versions and capabilities" do
      assert {:error, {:invalid_protocol_version, :version}} =
               Endpoint.new("local", Map.put(valid_attrs(), :protocol_version, ""))

      assert {:error, {:invalid_protocol_version, :version}} =
               Endpoint.new("local", Map.put(valid_attrs(), :protocol_version, 2025))

      assert {:error, {:invalid_capabilities, :capabilities}} =
               Endpoint.new("local", Map.put(valid_attrs(), :capabilities, [:roots]))

      assert {:ok, %Endpoint{capabilities: %{}, protocol_version: "2026-07-28"}} =
               Endpoint.new(
                 "local",
                 valid_attrs()
                 |> Map.put(:capabilities, nil)
                 |> Map.put(:protocol_version, "2026-07-28")
               )
    end

    test "validates request timeouts" do
      assert {:ok, %Endpoint{timeouts: %{request_ms: 250}}} =
               Endpoint.new("local", Map.put(valid_attrs(), :timeouts, %{"request_ms" => 250}))

      assert {:ok, %Endpoint{timeouts: %{request_ms: 30_000}}} =
               Endpoint.new("local", Map.put(valid_attrs(), :timeouts, nil))

      assert {:error, {:invalid_timeouts, :request_ms}} =
               Endpoint.new("local", Map.put(valid_attrs(), :timeouts, %{request_ms: 0}))

      assert {:error, {:invalid_timeouts, :request_ms}} =
               Endpoint.new("local", Map.put(valid_attrs(), :timeouts, %{request_ms: "1000"}))

      assert {:error, {:invalid_timeouts, :timeouts}} =
               Endpoint.new("local", Map.put(valid_attrs(), :timeouts, 1_000))
    end
  end

  describe "streamable HTTP URL normalization" do
    test "splits a full url into base url and path with its query" do
      assert {:ok, endpoint} =
               http_endpoint(url: "https://mcp.example.test/v1/mcp?tenant=one#frag")

      assert {:streamable_http, opts} = endpoint.transport
      assert opts[:base_url] == "https://mcp.example.test"
      assert opts[:mcp_path] == "/v1/mcp?tenant=one"
      refute Keyword.has_key?(opts, :url)
    end

    test "uses /mcp when the url has no path" do
      assert {:ok, endpoint} = http_endpoint(url: "https://mcp.example.test")
      assert {:streamable_http, opts} = endpoint.transport
      assert opts[:base_url] == "https://mcp.example.test"
      assert opts[:mcp_path] == "/mcp"
    end

    test "marks a non-binary url as an invalid base url" do
      assert {:ok, endpoint} = http_endpoint(url: :not_a_url)
      assert {:streamable_http, [base_url: :invalid]} = endpoint.transport
    end

    test "splits a pathful base url unless an explicit path is given" do
      assert {:ok, split} = http_endpoint(base_url: "https://mcp.example.test/rpc")
      assert {:streamable_http, split_opts} = split.transport
      assert split_opts[:base_url] == "https://mcp.example.test"
      assert split_opts[:mcp_path] == "/rpc"

      assert {:ok, kept} =
               http_endpoint(base_url: "https://mcp.example.test/rpc", mcp_path: "/other")

      assert {:streamable_http, kept_opts} = kept.transport
      assert kept_opts[:base_url] == "https://mcp.example.test/rpc"
      assert kept_opts[:mcp_path] == "/other"

      assert {:ok, root} = http_endpoint(base_url: "https://mcp.example.test/")
      assert {:streamable_http, [base_url: "https://mcp.example.test/"]} = root.transport
    end
  end

  describe "identity_projection/1" do
    test "projects HTTP endpoints without headers or credentials" do
      {:ok, endpoint} =
        Endpoint.new("remote", %{
          transport:
            {:streamable_http,
             url: "https://mcp.example.test/mcp", headers: [{"authorization", "Bearer secret"}]},
          client_info: @client_info,
          capabilities: %{"roots" => %{}},
          timeouts: %{request_ms: 900}
        })

      projection = Endpoint.identity_projection(endpoint)

      assert projection == %{
               transport: %{
                 type: :streamable_http,
                 base_url: "https://mcp.example.test",
                 mcp_path: "/mcp"
               },
               protocol_version: "2025-06-18",
               capabilities: %{"roots" => %{}},
               request_timeout_ms: 900,
               client_name: "endpoint-validation-test"
             }

      refute inspect(projection) =~ "secret"
    end

    test "projects other transports by type only" do
      {:ok, endpoint} = Endpoint.new("local", valid_attrs())
      assert %{transport: %{type: :stdio}} = Endpoint.identity_projection(endpoint)
    end
  end

  defp http_endpoint(opts) do
    Endpoint.new("remote", %{transport: {:streamable_http, opts}, client_info: @client_info})
  end

  defp valid_attrs do
    %{transport: {:stdio, command: "echo"}, client_info: @client_info}
  end
end
