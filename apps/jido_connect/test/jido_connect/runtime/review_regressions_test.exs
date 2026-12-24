defmodule Jido.Connect.Runtime.ReviewRegressionsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.RuntimeFixtures

  @input %{repo: "org/repo"}

  setup do
    {context, lease} = RuntimeFixtures.context_and_lease()
    %{spec: RuntimeFixtures.spec(), context: context, lease: lease}
  end

  test "nil or non-map context and lease options return required errors instead of raising",
       %{spec: spec, context: context, lease: lease} do
    for context_opt <- [nil, [tenant_id: "tenant_1"]] do
      assert {:error, %Connect.Error.AuthError{reason: :context_required}} =
               Connect.invoke(spec, "demo.repo.show", @input,
                 context: context_opt,
                 credential_lease: lease
               )

      assert {:error, %Connect.Error.AuthError{reason: :context_required}} =
               Connect.prepare(spec, "demo.repo.show", @input,
                 context: context_opt,
                 credential_lease: lease
               )
    end

    assert {:error, %Connect.Error.AuthError{reason: :credential_lease_required}} =
             Connect.invoke(spec, "demo.repo.show", @input,
               context: context,
               credential_lease: nil
             )

    assert {:error, %Connect.Error.AuthError{reason: :credential_lease_required}} =
             Connect.poll(spec, "demo.repo.changed", @input,
               context: context,
               credential_lease: nil
             )
  end
end
