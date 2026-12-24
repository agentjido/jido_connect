defmodule Jido.Connect.Review.LeaseConnectionBindingTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Connection, CredentialLease, Error}

  test "rejects leases bound to a different provider, profile, or owner type" do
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
        expires_at: DateTime.add(DateTime.utc_now(), 60, :second)
      )

    assert :ok = CredentialLease.validate_connection_binding(lease, connection)

    for {field, value} <- [provider: :slack, profile: :bot, owner_type: :tenant] do
      mismatched = Map.put(lease, field, value)

      assert {:error,
              %Error.AuthError{
                reason: :credential_connection_mismatch,
                details: %{field: ^field, actual: ^value}
              }} = CredentialLease.validate_connection_binding(mismatched, connection)

      refute CredentialLease.matches_connection?(mismatched, connection)
    end
  end
end
