defmodule Jido.Connect.Review.LeaseExpiryBoundaryTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{CredentialLease, Error}

  test "a lease is expired at exactly its expires_at instant" do
    expires_at = ~U[2026-01-01 00:00:00Z]

    lease =
      CredentialLease.new!(%{connection_id: "conn_1", expires_at: expires_at, fields: %{}})

    refute CredentialLease.expired?(lease, DateTime.add(expires_at, -1, :second))
    assert :ok = CredentialLease.require_unexpired(lease, DateTime.add(expires_at, -1, :second))

    assert CredentialLease.expired?(lease, expires_at)

    assert {:error, %Error.AuthError{reason: :credential_lease_expired}} =
             CredentialLease.require_unexpired(lease, expires_at)
  end
end
