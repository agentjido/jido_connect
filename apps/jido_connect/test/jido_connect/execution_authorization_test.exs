defmodule Jido.Connect.ExecutionAuthorizationTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Jido.Connect
  alias Jido.Connect.{Error, ExecutionAuthorization, RuntimeFixtures}

  defmodule FourArityValidator do
    @behaviour ExecutionAuthorization

    @impl true
    def validate(evidence, prepared, _context, %{expected_plan: expected}) do
      evidence.plan_id == prepared.id and expected == prepared.id
    end
  end

  defmodule NoValidateFunction do
    def check(_evidence), do: true
  end

  defmodule TupleValidator do
    def approve(evidence, prepared, _context, validator_context) do
      if evidence.plan_id == prepared.id, do: {:ok, validator_context}, else: :rejected
    end
  end

  setup do
    spec =
      RuntimeFixtures.spec(%{
        action: %{mutation?: true, risk: :write, confirmation: :always}
      })

    {context, lease} = RuntimeFixtures.context_and_lease()
    action = hd(spec.actions)

    {:ok, prepared} =
      Connect.prepare(spec, "demo.repo.show", %{repo: "agentjido/jido_connect"},
        context: context,
        credential_lease: lease,
        binding_ref: "binding_1"
      )

    previous = Application.fetch_env(:jido_connect, :direct_mutation_mode)

    on_exit(fn ->
      case previous do
        {:ok, value} -> Application.put_env(:jido_connect, :direct_mutation_mode, value)
        :error -> Application.delete_env(:jido_connect, :direct_mutation_mode)
      end
    end)

    %{action: action, context: context, prepared: prepared}
  end

  describe "require_direct_allowed/3" do
    test "allows direct mutation by default and logs a deprecation warning", state do
      Application.delete_env(:jido_connect, :direct_mutation_mode)

      log =
        capture_log(fn ->
          assert :ok =
                   ExecutionAuthorization.require_direct_allowed(state.action, state.context, [])
        end)

      assert log =~ "Direct mutation invocation is deprecated"
    end

    test "the application setting can deny direct mutation", state do
      Application.put_env(:jido_connect, :direct_mutation_mode, :deny)

      assert {:error,
              %Error.AuthError{
                reason: :execution_authorization_required,
                details: %{action_id: "demo.repo.show"}
              }} = ExecutionAuthorization.require_direct_allowed(state.action, state.context, %{})
    end

    test "an unknown mode is a configuration error", state do
      assert {:error,
              %Error.ConfigError{
                key: :direct_mutation_mode,
                details: %{mode: :sometimes}
              }} =
               ExecutionAuthorization.require_direct_allowed(state.action, state.context, %{
                 direct_mutation_mode: :sometimes
               })
    end

    test "required_for_ai actions without an actor do not need confirmation", state do
      action = %{state.action | confirmation: :required_for_ai, risk: :write}
      context = %{state.context | actor: nil}

      refute ExecutionAuthorization.confirmation_required?(action, context)

      assert ExecutionAuthorization.confirmation_required?(action, %{
               state.context
               | actor: %{"type" => "assistant"}
             })

      assert :ok =
               ExecutionAuthorization.require_direct_allowed(action, context,
                 direct_mutation_mode: :deny
               )
    end
  end

  describe "validate/4" do
    test "four arity function validators receive the authorization context", state do
      test_pid = self()

      validator = fn evidence, prepared, _context, validator_context ->
        send(test_pid, {:validator_context, validator_context})
        evidence.plan_id == prepared.id
      end

      assert :ok =
               ExecutionAuthorization.validate(state.prepared, state.action, state.context, %{
                 execution_authorization: %{plan_id: state.prepared.id},
                 authorization_validator: validator,
                 authorization_context: %{approver: "user_1"}
               })

      assert_received {:validator_context, %{approver: "user_1"}}
    end

    test "module validators may export validate/4", state do
      opts = [
        execution_authorization: %{plan_id: state.prepared.id},
        authorization_validator: FourArityValidator,
        authorization_context: %{expected_plan: state.prepared.id}
      ]

      assert :ok =
               ExecutionAuthorization.validate(state.prepared, state.action, state.context, opts)

      assert {:error, %Error.AuthError{reason: :invalid_execution_authorization} = error} =
               ExecutionAuthorization.validate(
                 state.prepared,
                 state.action,
                 state.context,
                 Keyword.put(opts, :authorization_context, %{expected_plan: "other"})
               )

      assert error.details == %{
               action_id: "demo.repo.show",
               prepared_action_id: state.prepared.id
             }
    end

    test "module validators without validate/3 or validate/4 are configuration errors", state do
      assert {:error,
              %Error.ConfigError{
                key: :authorization_validator,
                details: %{module: NoValidateFunction}
              }} =
               ExecutionAuthorization.validate(state.prepared, state.action, state.context,
                 execution_authorization: %{plan_id: state.prepared.id},
                 authorization_validator: NoValidateFunction
               )
    end

    test "module and function tuples may return {:ok, value}", state do
      opts = [
        execution_authorization: %{plan_id: state.prepared.id},
        authorization_validator: {TupleValidator, :approve}
      ]

      assert :ok =
               ExecutionAuthorization.validate(state.prepared, state.action, state.context, opts)

      assert {:error, %Error.AuthError{reason: :invalid_execution_authorization}} =
               ExecutionAuthorization.validate(
                 state.prepared,
                 state.action,
                 state.context,
                 Keyword.put(opts, :execution_authorization, %{plan_id: "other"})
               )
    end

    test "unsupported validator values are configuration errors", state do
      assert {:error,
              %Error.ConfigError{
                key: :authorization_validator,
                message: "Invalid execution authorization validator",
                details: %{action_id: "demo.repo.show"}
              }} =
               ExecutionAuthorization.validate(state.prepared, state.action, state.context,
                 execution_authorization: %{plan_id: state.prepared.id},
                 authorization_validator: fn _evidence -> true end
               )
    end

    test "actions without confirmation skip validation", state do
      action = %{state.action | confirmation: :none, risk: :read}

      assert :ok = ExecutionAuthorization.validate(state.prepared, action, state.context, [])
    end
  end
end
