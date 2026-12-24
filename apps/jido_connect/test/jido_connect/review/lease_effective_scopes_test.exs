defmodule Jido.Connect.Review.LeaseEffectiveScopesTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Authorization, Connection, Context, CredentialLease, Error}

  test "a lease cannot claim scopes the durable connection does not have" do
    connection =
      Connection.new!(%{
        id: "conn_1",
        provider: :github,
        profile: :user,
        tenant_id: "tenant_1",
        owner_type: :user,
        owner_id: "user_1",
        status: :connected,
        scopes: ["repo"]
      })

    lease =
      CredentialLease.from_connection!(connection, %{},
        scopes: ["repo", "admin:org"],
        expires_at: DateTime.add(DateTime.utc_now(), 60, :second)
      )

    context =
      Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    operation = %{
      id: "github.org.admin",
      auth_profile: :user,
      auth_profiles: [:user],
      scopes: ["admin:org"],
      policies: [],
      host_policy_required?: false,
      scope_resolver: nil
    }

    assert CredentialLease.effective_scopes(lease, connection) == ["repo"]

    assert {:error, %Error.AuthError{reason: :missing_scopes, missing_scopes: ["admin:org"]}} =
             Authorization.authorize(operation, %{}, context, lease)
  end
end
