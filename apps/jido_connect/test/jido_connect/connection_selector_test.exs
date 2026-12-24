defmodule Jido.Connect.ConnectionSelectorTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.RuntimeFixtures

  test "connection selectors model shared credential lookup intent" do
    assert {:ok,
            %Connect.ConnectionSelector{
              provider: :github,
              strategy: :per_actor,
              tenant_id: "tenant_1",
              actor_id: "user_1",
              owner_type: :user,
              owner_id: "user_1"
            } = per_actor} =
             Connect.ConnectionSelector.per_actor(:github, "tenant_1", "user_1", profile: :user)

    assert {:ok,
            %Connect.ConnectionSelector{
              strategy: :tenant_default,
              owner_type: :tenant,
              owner_id: "tenant_1"
            }} =
             Connect.ConnectionSelector.tenant_default(:slack, "tenant_1", profile: :bot)

    assert {:ok,
            %Connect.ConnectionSelector{
              strategy: :org_default,
              owner_type: :org,
              owner_id: "org_1"
            }} =
             Connect.ConnectionSelector.org_default(:github, "tenant_1", "org_1",
               profile: :installation
             )

    assert {:ok,
            %Connect.ConnectionSelector{
              strategy: :installation,
              owner_type: :installation,
              owner_id: "installation_1"
            }} =
             Connect.ConnectionSelector.installation(:github, "tenant_1", "installation_1",
               profile: :installation
             )

    assert {:ok, %Connect.ConnectionSelector{strategy: :system, owner_type: :system}} =
             Connect.ConnectionSelector.system(:stripe, profile: :api_key)

    assert {:ok, %Connect.ConnectionSelector{strategy: :explicit, connection_id: "conn_1"}} =
             Connect.ConnectionSelector.explicit(:github, "conn_1", profile: :user)

    connection =
      Connect.Connection.new!(%{
        id: "conn_1",
        provider: :github,
        profile: :user,
        tenant_id: "tenant_1",
        owner_type: :user,
        owner_id: "user_1",
        status: :connected,
        scopes: ["repo"]
      })

    assert {:ok, ^connection} =
             Connect.ConnectionSelector.resolve(per_actor, fn ^per_actor -> connection end)

    assert Connect.ConnectionSelector.matches_connection?(per_actor, connection)
    assert Connect.ConnectionSelector.selector_mismatch(per_actor, connection) == nil
    assert Connect.ConnectionSelector.missing_scopes(per_actor, connection) == []

    assert {:ok, explicit_selector} = Connect.ConnectionSelector.from_connection(connection)
    assert explicit_selector.strategy == :explicit
    assert explicit_selector.connection_id == "conn_1"
    assert Connect.ConnectionSelector.matches_connection?(explicit_selector, connection)

    missing_scope_selector = %{per_actor | required_scopes: ["repo", "admin:org"]}

    assert Connect.ConnectionSelector.missing_scopes(missing_scope_selector, connection) == [
             "admin:org"
           ]

    assert Connect.ConnectionSelector.selector_mismatch(missing_scope_selector, connection) ==
             {:required_scopes, ["admin:org"], ["repo"]}

    assert Connect.ConnectionSelector.selector_mismatch(
             %{per_actor | owner_id: "other"},
             connection
           ) ==
             {:owner_id, "other", "user_1"}

    assert {:ok, ^per_actor} = Connect.ConnectionSelector.normalize(Map.from_struct(per_actor))
  end

  defmodule ModuleResolver do
    def resolve(selector, test_pid) do
      send(test_pid, {:resolve_called, selector})
      {:ok, RuntimeFixtures.context_and_lease() |> elem(0) |> Map.fetch!(:connection)}
    end

    def resolve_nothing(_selector), do: :not_found
  end

  describe "constructors without extra attributes" do
    test "build selectors from positional arguments only" do
      assert {:ok, %Connect.ConnectionSelector{strategy: :per_actor, profile: nil}} =
               Connect.ConnectionSelector.per_actor(:github, "tenant_1", "user_1")

      assert {:ok, %Connect.ConnectionSelector{strategy: :tenant_default, owner_id: "tenant_1"}} =
               Connect.ConnectionSelector.tenant_default(:github, "tenant_1")

      assert {:ok, %Connect.ConnectionSelector{strategy: :org_default, owner_id: "org_1"}} =
               Connect.ConnectionSelector.org_default(:github, "tenant_1", "org_1")

      assert {:ok, %Connect.ConnectionSelector{strategy: :installation, owner_id: "inst_1"}} =
               Connect.ConnectionSelector.installation(:github, "tenant_1", "inst_1")

      assert {:ok, %Connect.ConnectionSelector{strategy: :system, owner_type: :system}} =
               Connect.ConnectionSelector.system(:github)

      assert {:ok, %Connect.ConnectionSelector{profile: :bot, connection_id: "conn_1"}} =
               Connect.ConnectionSelector.explicit(:slack, "conn_1", %{profile: :bot})
    end
  end

  test "normalize rejects invalid attribute maps and non-maps" do
    assert :error = Connect.ConnectionSelector.normalize(%{provider: "not an atom", strategy: 1})
    assert :error = Connect.ConnectionSelector.normalize("conn_1")
  end

  test "resolve supports two arity functions, extra arguments, and unsupported resolvers" do
    {context, _lease} = RuntimeFixtures.context_and_lease()
    connection = context.connection
    operation = %{action_id: "demo.repo.show"}

    assert {:ok, ^connection} =
             Connect.ConnectionSelector.resolve(
               "conn_1",
               fn "conn_1", ^operation -> {:ok, connection} end,
               operation
             )

    assert {:ok, ^connection} =
             Connect.ConnectionSelector.resolve("conn_1", {ModuleResolver, :resolve, [self()]})

    assert_received {:resolve_called, "conn_1"}

    assert :error =
             Connect.ConnectionSelector.resolve("conn_1", {ModuleResolver, :resolve_nothing})

    assert :error = Connect.ConnectionSelector.resolve("conn_1", :not_a_resolver)

    assert :error =
             Connect.ConnectionSelector.resolve("conn_1", fn _id -> {:error, %URI{}} end)
  end

  test "blank selector fields act as wildcards" do
    {context, _lease} = RuntimeFixtures.context_and_lease()
    {:ok, selector} = Connect.ConnectionSelector.system(:demo)

    assert Connect.ConnectionSelector.selector_mismatch(
             %{selector | owner_type: nil, owner_id: "", tenant_id: ""},
             context.connection
           ) == nil
  end
end
