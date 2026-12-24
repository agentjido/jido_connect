defmodule Jido.Connect.Jido.RuntimeContextTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{ConnectionSelector, Context, Error, RuntimeFixtures}
  alias Jido.Connect.Jido.RuntimeContext

  setup do
    {:ok, selector} = ConnectionSelector.per_actor(:demo, "tenant_1", "user_1", profile: :user)

    context =
      Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection_selector: selector
      })

    %{context: context, selector: selector}
  end

  test "a selector that resolves to nothing requires a connection", %{
    context: context,
    selector: selector
  } do
    runtime_context = %{connection_resolver: fn _selector -> nil end}

    assert {:error,
            %Error.AuthError{
              reason: :connection_required,
              details: %{connection_selector: ^selector, trigger_id: "demo.repo.changed"}
            }} =
             RuntimeContext.resolve_connection(
               context,
               runtime_context,
               RuntimeFixtures.sensor_projection(),
               %{trigger_id: "demo.repo.changed"}
             )
  end

  test "contexts without a connection or selector pass through unchanged", %{context: context} do
    context = %{context | connection_selector: nil}

    assert {:ok, ^context} =
             RuntimeContext.resolve_connection(
               context,
               %{},
               RuntimeFixtures.sensor_projection(),
               %{}
             )
  end
end
