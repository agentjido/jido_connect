defmodule Jido.Connect.PolicyTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Error, Policy, RuntimeFixtures}

  defmodule TuplePolicy do
    def allow(_operation, _input, _context, _connection), do: :allowed

    def with_extra(operation, _input, _context, _connection, test_pid, verdict) do
      send(test_pid, {:policy_extra, Map.get(operation, :action_id)})
      verdict
    end
  end

  defmodule NoAuthorizePolicy do
    def something_else, do: :ok
  end

  defmodule DenyModulePolicy do
    def authorize(_operation, _input, _context, _connection), do: {:deny, :not_owner}
  end

  setup do
    {context, _lease} = RuntimeFixtures.context_and_lease()
    %{context: context, connection: context.connection}
  end

  defp operation, do: %{action_id: "demo.repo.show"}

  test "a policy without a context is rejected before it runs", %{connection: connection} do
    policy = fn _, _, _, _ -> flunk("policy must not run without a context") end

    assert {:error, %Error.AuthError{reason: :context_required}} =
             Policy.authorize(policy, operation(), %{}, nil, connection, %{})
  end

  test "a nil policy without a context allows operations that do not require one",
       %{connection: connection} do
    assert :ok = Policy.authorize(nil, operation(), %{}, nil, connection, %{})

    assert {:error, %Error.AuthError{reason: :policy_denied, connection_id: "conn_1"} = error} =
             Policy.authorize(
               nil,
               Map.put(operation(), :host_policy_required?, true),
               %{},
               nil,
               connection,
               %{}
             )

    assert error.details == %{operation_id: "demo.repo.show", reason: "policy_required"}
  end

  test "five arity policies receive the policy attributes", %{
    context: context,
    connection: connection
  } do
    test_pid = self()

    policy = fn operation, input, _context, connection, attrs ->
      send(test_pid, {:policy_called, operation.action_id, input, connection.id, attrs})
      {:ok, :approved}
    end

    assert :ok =
             Policy.authorize(policy, operation(), %{repo: "a/b"}, context, connection, %{
               tool: "demo"
             })

    assert_received {:policy_called, "demo.repo.show", %{repo: "a/b"}, "conn_1", %{tool: "demo"}}
  end

  test "module and function tuples are called with and without extra arguments", %{
    context: context,
    connection: connection
  } do
    assert :ok =
             Policy.authorize({TuplePolicy, :allow}, operation(), %{}, context, connection, %{})

    assert :ok =
             Policy.authorize(
               {TuplePolicy, :with_extra, [self(), true]},
               operation(),
               %{},
               context,
               connection,
               %{}
             )

    assert_received {:policy_extra, "demo.repo.show"}

    assert {:error, %Error.AuthError{reason: :policy_denied, details: details}} =
             Policy.authorize(
               {TuplePolicy, :with_extra, [self(), :denied]},
               %{trigger_id: "demo.repo.changed"},
               %{},
               context,
               connection,
               %{}
             )

    assert details == %{operation_id: "demo.repo.changed", reason: "denied"}
  end

  test "policy modules must load and export authorize", %{
    context: context,
    connection: connection
  } do
    missing = Module.concat(__MODULE__, MissingPolicy)

    assert {:error,
            %Error.ConfigError{key: :policy, details: %{module: ^missing, reason: :nofile}}} =
             Policy.authorize(missing, operation(), %{}, context, connection, %{})

    assert {:error,
            %Error.ConfigError{
              key: :policy,
              message: "Policy module does not export authorize/4 or authorize/5",
              details: %{module: NoAuthorizePolicy}
            }} = Policy.authorize(NoAuthorizePolicy, operation(), %{}, context, connection, %{})

    assert {:error, %Error.AuthError{reason: :policy_denied, details: %{reason: "not_owner"}}} =
             Policy.authorize(DenyModulePolicy, operation(), %{}, context, connection, %{})
  end

  test "a behaviour module with only authorize/4 compiles without warnings and runs", %{
    context: context,
    connection: connection
  } do
    {[{policy, _binary}], diagnostics} =
      Code.with_diagnostics(fn ->
        Code.compile_string("""
        defmodule Jido.Connect.PolicyTest.FourArityBehaviourPolicy do
          @behaviour Jido.Connect.Policy

          @impl true
          def authorize(_operation, input, _context, _connection) do
            if Map.get(input, :allowed?), do: :ok, else: {:deny, :not_allowed}
          end
        end
        """)
      end)

    assert diagnostics == []

    assert :ok =
             Policy.authorize(policy, operation(), %{allowed?: true}, context, connection, %{})

    assert {:error, %Error.AuthError{reason: :policy_denied, details: %{reason: "not_allowed"}}} =
             Policy.authorize(policy, operation(), %{}, context, connection, %{})
  end

  test "unsupported policy values are configuration errors", %{
    context: context,
    connection: connection
  } do
    assert {:error,
            %Error.ConfigError{
              key: :policy,
              details: %{policy: ~s("allow everything")}
            }} =
             Policy.authorize("allow everything", operation(), %{}, context, connection, %{})
  end

  test "policy error returns are preserved or converted into denials", %{
    context: context,
    connection: connection
  } do
    auth_error = Error.auth("Custom deny", reason: :custom)

    assert {:error, ^auth_error} =
             Policy.authorize(
               fn _, _, _, _ -> {:error, auth_error} end,
               operation(),
               %{},
               context,
               connection,
               %{}
             )

    assert {:error, %Error.AuthError{reason: :policy_denied, details: %{reason: reason}}} =
             Policy.authorize(
               fn _, _, _, _ -> {:error, %URI{host: "example.com"}} end,
               operation(),
               %{},
               context,
               connection,
               %{}
             )

    assert %{"struct" => "Elixir.URI", "host" => "example.com"} = reason

    assert {:error, %Error.AuthError{reason: :policy_denied, details: %{reason: "suspended"}}} =
             Policy.authorize(
               fn _, _, _, _ -> {:error, :suspended} end,
               operation(),
               %{},
               context,
               connection,
               %{}
             )
  end

  test "invalid policy returns are configuration errors with sanitized details", %{
    context: context,
    connection: connection
  } do
    assert {:error,
            %Error.ConfigError{
              key: :policy,
              message: "Policy returned an invalid value",
              details: %{operation_id: nil, connection_id: "conn_1", returned: returned}
            }} =
             Policy.authorize(
               fn _, _, _, _ -> %{access_token: "secret-token", verdict: :maybe} end,
               %{},
               %{},
               context,
               connection,
               %{}
             )

    assert returned == %{"access_token" => "[redacted]", "verdict" => "maybe"}
  end

  test "policies that throw become execution errors", %{context: context, connection: connection} do
    assert {:error,
            %Error.ExecutionError{
              phase: :policy,
              details: %{kind: :throw, reason: "halt", operation_id: "demo.repo.show"}
            }} =
             Policy.authorize(
               fn _, _, _, _ -> throw(:halt) end,
               operation(),
               %{},
               context,
               connection,
               %{}
             )
  end
end
