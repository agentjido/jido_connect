defmodule Jido.Connect.ConnectorCapabilityTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{ConnectorCapability, RuntimeFixtures, Spec, TriggerSpec}

  test "from_spec derives auth, trigger, and metadata capabilities without a module" do
    spec =
      Spec.new!(%{
        id: :demo,
        name: "Demo",
        status: :experimental,
        auth_profiles: [RuntimeFixtures.auth_profile()],
        actions: [],
        triggers: [TriggerSpec.new!(RuntimeFixtures.trigger_attrs())],
        metadata: %{
          capabilities: [
            [id: "demo.setup", kind: :setup, feature: :guided_setup, label: "Guided setup"]
          ]
        }
      })

    capabilities = ConnectorCapability.from_spec(spec)

    assert Enum.map(capabilities, &{&1.id, &1.kind}) == [
             {"demo.auth.user", :auth},
             {"demo.poll", :poll},
             {"demo.setup", :setup}
           ]

    setup = List.last(capabilities)
    assert setup.provider == :demo
    assert setup.status == :experimental
    assert setup.module == nil

    assert %{id: "demo.setup", module: nil, provider: :demo, feature: :guided_setup} =
             ConnectorCapability.to_map(setup)
  end

  test "to_map renders the module name" do
    [auth | _rest] = ConnectorCapability.from_spec(RuntimeFixtures.spec(), RuntimeFixtures)

    assert ConnectorCapability.to_map(auth).module == "Jido.Connect.RuntimeFixtures"
  end
end
