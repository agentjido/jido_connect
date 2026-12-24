defmodule Jido.Connect.ProviderResponseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.ProviderResponse

  test "normalizes a successful response with list headers" do
    assert {:ok, %ProviderResponse{} = response} =
             ProviderResponse.from_result(
               :demo,
               {:ok,
                %{
                  status: 201,
                  headers: [{"X-Request-Id", ["req-1", "req-2"]}, {"Retry-After", "soon"}],
                  body: %{"id" => 1}
                }},
               operation: :create_issue
             )

    assert response.operation == "create_issue"
    assert response.request_id == "req-1"
    assert response.retry_after == nil
    assert response.delivery == :response_received
    assert response.headers == %{"x-request-id" => "req-1", "retry-after" => "soon"}
    assert ProviderResponse.success?(response)
    assert ProviderResponse.retry_guidance(response) == :not_applicable
  end

  test "responses without usable headers default to an empty header map" do
    assert {:ok, response} =
             ProviderResponse.from_result(:demo, {:ok, %{status: 404, headers: nil}})

    assert response.headers == %{}
    assert response.request_id == nil
    assert response.operation == nil
    assert response.delivery == :rejected
    refute ProviderResponse.success?(response)
    assert ProviderResponse.retry_guidance(response) == :do_not_retry
  end

  test "unexpected values become response_received envelopes" do
    assert {:ok, response} =
             ProviderResponse.from_result(:demo, :not_a_response, operation: "list")

    assert response.reason == :unexpected_response
    assert response.delivery == :response_received
    assert response.body == :not_a_response
    assert response.operation == "list"
    refute ProviderResponse.retryable?(response)
  end

  test "transport errors keep codes and value-free details" do
    assert {:ok, text} = ProviderResponse.from_result(:demo, {:error, "socket closed: secret"})
    assert text.reason == :transport_error
    assert text.reason_details == %{source: :text, bytes: 21}
    assert text.delivery == :sent_outcome_unknown

    assert {:ok, map} = ProviderResponse.from_result(:demo, {:error, %{code: 7}})
    assert map.reason == :transport_error
    assert map.reason_details == %{source: :map}

    assert {:ok, tuple} = ProviderResponse.from_result(:demo, {:error, {"bad", 1}})
    assert tuple.reason == :transport_error
    assert tuple.reason_details == %{source: :tuple, arity: 2}

    assert {:ok, refused} = ProviderResponse.from_result(:demo, {:error, {:econnrefused, 1}})
    assert refused.reason == :econnrefused
    assert refused.delivery == :not_sent
    assert ProviderResponse.retry_guidance(refused) == :safe_to_retry

    refute inspect(ProviderResponse.to_public_map(text)) =~ "secret"
  end

  test "reason codes fall back to transport_error for unsupported terms" do
    assert ProviderResponse.reason_code(42) == :transport_error
    assert ProviderResponse.reason_code({}) == :transport_error
    assert ProviderResponse.reason_code(true) == :transport_error
    assert ProviderResponse.reason_code(%{reason: {:timeout, 5_000}}) == :timeout
  end

  test "new keeps only recognized reason detail shapes" do
    assert %ProviderResponse{reason_details: %{source: :text, bytes: 4}} =
             ProviderResponse.new!(%{
               provider: :demo,
               reason_details: %{source: :text, bytes: 4, value: "leak"}
             })

    assert %ProviderResponse{reason_details: %{source: :exception}} =
             ProviderResponse.new!(%{
               provider: :demo,
               reason_details: %{source: :exception, message: "leak"}
             })

    assert %ProviderResponse{reason_details: %{}} =
             ProviderResponse.new!(%{provider: :demo, reason_details: %{source: :other}})
  end
end
