defmodule Jido.Connect.ErrorTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error
  alias Jido.Connect.Error.Internal.UnknownError
  alias Jido.Connect.RuntimeFixtures

  test "builds structured auth errors" do
    error = Error.missing_scopes("conn_1", ["repo"])

    assert %Error.AuthError{} = error
    assert error.class == :auth
    assert error.reason == :missing_scopes
    assert error.connection_id == "conn_1"
    assert error.missing_scopes == ["repo"]
  end

  test "builds each public error type" do
    assert %Error.ValidationError{message: "bad"} = Error.validation("bad")
    assert %Error.AuthError{message: "auth"} = Error.auth("auth")

    assert %Error.ProviderError{message: "provider", provider: :demo} =
             Error.provider("provider", %{provider: :demo})

    assert %Error.ConfigError{message: "config", key: :demo} =
             Error.config("config", %{key: :demo})

    assert %Error.ExecutionError{message: "execution", phase: :run} =
             Error.execution("execution", phase: :run)

    assert %Error.InternalError{message: "internal"} = Error.internal("internal")

    assert %Error.ValidationError{reason: :input, details: %{errors: [:bad], operation: :parse}} =
             Error.zoi(:input, :bad, %{operation: :parse})

    assert %Error.AuthError{reason: :connection_required, details: %{action_id: "demo"}} =
             Error.connection_required(%{action_id: "demo"})
  end

  test "converts unknown values through Splode" do
    assert %{
             type: :unknown_error,
             class: :internal,
             message: "boom",
             details: %{},
             retryable?: false
           } = Error.to_map("boom")
  end

  test "serializes public errors with sanitized details and centralized retryability" do
    error =
      Error.provider("GitHub API request failed",
        provider: :github,
        status: 503,
        details: %{
          access_token: "secret-token",
          body: %{"message" => "temporarily unavailable", "private_key" => "secret-key"}
        }
      )

    assert %{
             type: :provider_error,
             class: :provider,
             message: "GitHub API request failed",
             details: %{
               "access_token" => "[redacted]",
               "body_summary" => %{
                 "type" => "map",
                 "size" => 2,
                 "keys" => ["message", "private_key"]
               }
             },
             retryable?: true
           } = Error.to_map(error)

    refute inspect(Error.to_map(error)) =~ "secret-token"
    refute inspect(Error.to_map(error)) =~ "secret-key"
    refute inspect(error.details) =~ "temporarily unavailable"
  end

  test "provider error details redact secrets nested in transport tuples" do
    error =
      Error.provider("Request failed",
        provider: :demo,
        details: %{reason: {:invalid_header, %{access_token: "secret-token"}}}
      )

    refute inspect(error) =~ "secret-token"
    refute inspect(Error.to_map(error)) =~ "secret-token"
  end

  test "provider error reasons use codes without raw transport values" do
    raw_reason = {:invalid_header_value, "authorization", "secret-token"}

    error =
      Error.provider("Request failed",
        provider: :demo,
        reason: raw_reason,
        details: %{reason: raw_reason}
      )

    assert error.reason == :invalid_header_value
    assert error.details.reason == :invalid_header_value
    refute inspect(error) =~ "secret-token"
    refute inspect(Error.to_map(error)) =~ "secret-token"
  end

  test "blocks blind retries for uncertain non-idempotent mutations" do
    action =
      RuntimeFixtures.spec(%{
        action: %{
          mutation?: true,
          risk: :external_write,
          confirmation: :always,
          provider_idempotency?: false
        }
      }).actions
      |> hd()

    error =
      Error.provider("Provider response was lost",
        provider: :demo,
        reason: :request_error
      )
      |> Error.with_action_context(action)

    assert error.delivery == :sent_outcome_unknown
    assert error.action_risk == :external_write
    refute Error.retryable?(error)
    assert Error.retry_guidance(error) == :do_not_retry

    public = Error.to_map(error)
    assert public.delivery == :sent_outcome_unknown
    assert public.retryable? == false
    assert public.retry_guidance == :do_not_retry
  end

  test "permits an uncertain retry when the action declares provider idempotency" do
    action =
      RuntimeFixtures.spec(%{
        action: %{
          mutation?: true,
          risk: :write,
          confirmation: :always,
          provider_idempotency?: true
        }
      }).actions
      |> hd()

    error =
      Error.provider("Provider response was lost",
        provider: :demo,
        reason: :request_error
      )
      |> Error.with_action_context(action)

    assert Error.retryable?(error)
    assert Error.retry_guidance(error) == :retry_with_idempotency
  end

  test "blocks a non-idempotent mutation retry after a 5xx response" do
    action =
      RuntimeFixtures.spec(%{
        action: %{
          mutation?: true,
          risk: :write,
          confirmation: :always,
          provider_idempotency?: false
        }
      }).actions
      |> hd()

    error =
      Error.provider("Provider failed after processing the request",
        provider: :demo,
        status: 503
      )
      |> Error.with_action_context(action)

    assert error.delivery == :rejected
    refute Error.retryable?(error)
    assert Error.retry_guidance(error) == :do_not_retry
  end

  test "requires idempotency for a mutation retry after a 5xx response" do
    action =
      RuntimeFixtures.spec(%{
        action: %{
          mutation?: true,
          risk: :write,
          confirmation: :always,
          provider_idempotency?: true
        }
      }).actions
      |> hd()

    error =
      Error.provider("Provider failed after processing the request",
        provider: :demo,
        status: 503
      )
      |> Error.with_action_context(action)

    assert Error.retryable?(error)
    assert Error.retry_guidance(error) == :retry_with_idempotency
  end

  test "error builders apply defaults when called without options" do
    assert %Error.ProviderError{
             message: "lost",
             delivery: :sent_outcome_unknown,
             mutation?: false,
             provider_idempotency?: false,
             details: %{}
           } = Error.provider("lost")

    assert %Error.ConfigError{message: "config", key: nil, details: %{}} = Error.config("config")

    assert %Error.ExecutionError{message: "execution", phase: nil, details: %{}} =
             Error.execution("execution")

    assert %Error.AuthError{reason: :connection_required, details: %{}} =
             Error.connection_required()

    assert %Error.AuthError{reason: :policy_denied, connection_id: "conn_1", details: %{}} =
             Error.policy_denied("conn_1")
  end

  test "unknown errors describe the wrapped value" do
    assert %UnknownError{message: "Unknown Jido Connect error", error: nil} =
             UnknownError.exception([])

    assert %UnknownError{message: "{:timeout, 5000}"} =
             UnknownError.exception(error: {:timeout, 5000})

    assert %UnknownError{message: "plain"} =
             UnknownError.exception(error: "plain")
  end

  test "classifies error types and Jido Connect error classes" do
    assert Error.type(Error.internal("internal")) == :internal_error
    assert Error.type(%URI{}) == :unknown_error
    assert Error.type(:timeout) == :unknown_error

    assert Error.error?(%{class: :auth})
    refute Error.error?(%{class: :other})
    refute Error.error?(:timeout)

    assert %{type: :internal_error, class: :internal, retry_guidance: :not_applicable} =
             Error.to_map(Error.internal("internal"))
  end

  test "unsent provider requests and transport execution failures are retryable" do
    unsent = Error.provider("Connection refused", reason: :econnrefused, mutation?: true)

    assert unsent.delivery == :not_sent
    assert Error.retryable?(unsent)
    assert Error.retry_guidance(unsent) == :safe_to_retry

    assert Error.retryable?(Error.execution("Timed out", phase: :timeout))
    assert Error.retryable?(Error.execution("Socket closed", phase: :transport))
    refute Error.retryable?(Error.execution("Handler failed", phase: :handler))
    assert Error.retry_guidance(Error.execution("Timed out", phase: :timeout)) == :not_applicable
  end

  test "provider details normalize transport tuple reasons under string keys" do
    error =
      Error.provider("Request failed",
        details: %{"reason" => {:closed, "authorization: secret-token"}}
      )

    assert error.details == %{"reason" => :closed}
    refute inspect(error) =~ "secret-token"
  end
end
