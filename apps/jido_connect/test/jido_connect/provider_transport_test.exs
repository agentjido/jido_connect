defmodule Jido.Connect.Provider.TransportTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.{Error, Http}
  alias Jido.Connect.Provider.Transport

  setup {Req.Test, :verify_on_exit!}

  test "builds bearer requests and executes through injected Req options" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/resource"
      assert %{"page" => "1"} = URI.decode_query(conn.query_string)
      assert ["Bearer token"] = Plug.Conn.get_req_header(conn, "authorization")
      assert ["jido-connect"] = Plug.Conn.get_req_header(conn, "user-agent")
      assert ["demo"] = Plug.Conn.get_req_header(conn, "x-provider")

      Req.Test.json(conn, %{ok: true})
    end)

    request =
      Transport.bearer_request("https://provider.test", "token",
        headers: [{"x-provider", "demo"}],
        req_options: [plug: {Req.Test, __MODULE__}]
      )

    assert {:ok, %{status: 200, body: %{"ok" => true}}} =
             Transport.request(request, :get, url: "/resource", params: [page: 1])
  end

  test "normalizes provider errors through the shared public error shape" do
    assert {:error,
            %Error.ProviderError{
              provider: :demo,
              reason: :http_error,
              status: 500,
              details: %{body_summary: %{type: :map, keys: ["token"]}}
            }} =
             Transport.provider_error({:ok, %{status: 500, body: %{"token" => "secret"}}},
               provider: :demo,
               message: "Demo request failed"
             )
  end

  test "basic requests send every write method through the injected plug" do
    Req.Test.expect(__MODULE__, 4, fn conn ->
      assert ["Basic " <> encoded] = Plug.Conn.get_req_header(conn, "authorization")
      assert Base.decode64!(encoded) == "user:pass"
      Req.Test.json(conn, %{method: conn.method})
    end)

    request = Transport.basic_request("https://provider.test", "user", "pass")
    plug = {Req.Test, __MODULE__}

    for {method, expected} <- [post: "POST", put: "PUT", patch: "PATCH", delete: "DELETE"] do
      assert {:ok, %{status: 200, body: %{"method" => ^expected}}} =
               Transport.request(request, method, url: "/resource", plug: plug, retry: false)
    end
  end

  test "bearer requests default to no extra headers" do
    request = Transport.bearer_request("https://provider.test", "token")

    assert request.headers["authorization"] == ["Bearer token"]
    assert request.headers["user-agent"] == ["jido-connect"]
  end

  test "map responses return the body only for successful map bodies" do
    assert {:ok, %{"id" => 1}} =
             Http.handle_map_response({:ok, %{status: 200, body: %{"id" => 1}}}, provider: :demo)

    assert {:error,
            %Error.ProviderError{
              reason: :http_error,
              status: 404,
              details: %{message: "provider returned 9 byte body"}
            }} =
             Http.handle_map_response({:ok, %{status: 404, body: "not found"}}, provider: :demo)

    assert {:error,
            %Error.ProviderError{
              message: "demo API request failed",
              details: %{message: "provider returned an error response"}
            }} = Http.handle_map_response({:ok, %{status: 200, body: [1]}}, provider: :demo)
  end

  test "unexpected results become unexpected_response provider errors" do
    assert {:error,
            %Error.ProviderError{
              provider: :demo,
              reason: :unexpected_response,
              delivery: :response_received,
              action_risk: :write,
              mutation?: true,
              details: %{response: %{reason: :unexpected_response, operation: "sync"}}
            }} =
             Transport.provider_error(:surprise,
               provider: :demo,
               operation: :sync,
               risk: :write
             )
  end
end
