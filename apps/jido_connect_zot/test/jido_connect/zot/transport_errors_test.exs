defmodule Jido.Connect.Zot.TransportErrorsTest do
  use ExUnit.Case, async: false

  import Jido.Connect.Zot.TestFixtures
  alias Jido.Connect.{Error, Zot.Client.Transport}

  defmodule ProtocolErrorAdapter do
    def run(request) do
      {request,
       %Req.HTTPError{
         protocol: :http1,
         reason: {:invalid_header, "authorization: Basic test-key"}
       }}
    end
  end

  defmodule MessageErrorAdapter do
    def run(request), do: {request, %RuntimeError{message: "api_key=test-key"}}
  end

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_zot, :req_options, plug: {Req.Test, __MODULE__})
    on_exit(fn -> Application.delete_env(:jido_connect_zot, :req_options) end)
  end

  # External test reported that timeout and disconnect were indistinguishable.
  for {cause, delivery} <- [
        timeout: :sent_outcome_unknown,
        closed: :sent_outcome_unknown,
        econnrefused: :not_sent,
        nxdomain: :not_sent
      ] do
    test "preserves the #{cause} transport cause through the action boundary" do
      cause = unquote(cause)
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, cause))

      assert {:error, %Error.ProviderError{} = error} = invoke("zot.registry.ping", %{})
      assert error.reason == :request_error
      assert error.details.cause == %{type: Req.TransportError, reason: cause}
      assert error.message =~ Atom.to_string(cause)
      assert error.delivery == unquote(delivery)
      refute error.mutation?
      assert Error.retry_guidance(error) == :safe_to_retry
    end
  end

  test "marks writes that never reached the registry as safe to retry" do
    Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

    assert {:error, error} =
             Transport.request(runtime(), :put, "/v2/team/app/manifests/v1", body: "{}")

    assert error.delivery == :not_sent
    assert error.mutation?
    assert Error.retry_guidance(error) == :safe_to_retry
  end

  test "keeps rate-limit retry hints on rejected responses" do
    Req.Test.expect(__MODULE__, fn conn ->
      conn
      |> Plug.Conn.put_resp_header("retry-after", "30")
      |> Plug.Conn.send_resp(429, "")
    end)

    assert {:error, error} = invoke("zot.registry.ping", %{})
    assert error.reason == :http_error
    assert error.status == 429
    assert error.delivery == :rejected
    assert error.details.retry_after == 30
  end

  test "preserves upload failure diagnostics without allowing uncertain writes to retry" do
    Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :timeout))

    assert {:error, error} =
             Transport.request(runtime(), :put, "/v2/team/app/manifests/v1", body: "{}")

    assert error.reason == :request_error
    assert error.details.cause == %{type: Req.TransportError, reason: :timeout}
    assert error.delivery == :sent_outcome_unknown
    assert error.mutation?
    assert Error.retry_guidance(error) == :do_not_retry
  end

  test "keeps protocol cause codes while dropping opaque text that may contain credentials" do
    Application.put_env(:jido_connect_zot, :req_options, adapter: ProtocolErrorAdapter)

    assert {:error, error} = invoke("zot.registry.ping", %{})
    assert error.details.cause == %{type: Req.HTTPError, reason: :invalid_header}
    assert error.message =~ "invalid_header"
    refute inspect(error) =~ "test-key"
    refute Jason.encode!(Error.to_map(error)) =~ "test-key"
  end

  test "summarizes arbitrary adapter exceptions without exposing their messages" do
    Application.put_env(:jido_connect_zot, :req_options, adapter: MessageErrorAdapter)

    assert {:error, error} = invoke("zot.registry.ping", %{})
    assert error.details.cause == %{type: RuntimeError, reason: :unknown}
    refute inspect(error) =~ "test-key"
    refute Jason.encode!(Error.to_map(error)) =~ "test-key"
  end
end
