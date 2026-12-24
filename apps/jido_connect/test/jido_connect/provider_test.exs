defmodule Jido.Connect.ProviderTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog.Manifest
  alias Jido.Connect.{Error, Provider, RuntimeFixtures}

  defmodule ProjectedProvider do
    def integration, do: RuntimeFixtures.spec()
    def jido_projection, do: RuntimeFixtures.plugin_projection()
  end

  defmodule RaisingManifestProvider do
    def integration, do: RuntimeFixtures.spec()
    def jido_connect_manifest, do: raise("manifest exploded")
  end

  defmodule LegacyProvider do
    def integration, do: RuntimeFixtures.spec()
    def jido_action_modules, do: [LegacyProvider.Actions.Show]
    def jido_sensor_modules, do: [LegacyProvider.Sensors.Changed]
    def jido_plugin_module, do: LegacyProvider.Plugin
  end

  defmodule LegacyActionsOnlyProvider do
    def jido_action_modules, do: [LegacyActionsOnlyProvider.Actions.Show]
  end

  defmodule NonMapModulesProvider do
    def jido_connect_modules, do: [:not, :a, :map]
  end

  defmodule NoIntegration do
    def other, do: :ok
  end

  @missing Module.concat(__MODULE__, Missing)

  test "spec rejects modules and references that are not integrations" do
    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: NoIntegration}} =
             Provider.spec(NoIntegration)

    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: @missing}} =
             Provider.spec(@missing)

    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: "demo"}} =
             Provider.spec("demo")
  end

  test "manifest rejects modules and references that are not integrations" do
    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: @missing}} =
             Provider.manifest(@missing)

    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: NoIntegration}} =
             Provider.manifest(NoIntegration)

    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: "demo"}} =
             Provider.manifest("demo")
  end

  test "manifest built from a spec uses the generated projection modules" do
    assert {:ok, %Manifest{} = manifest} = Provider.manifest(ProjectedProvider)

    assert manifest.id == :demo
    assert manifest.generated_modules.actions == [RuntimeFixtures.Integration.Actions.ShowRepo]
    assert manifest.generated_modules.sensors == [RuntimeFixtures.Integration.Sensors.RepoChanged]
  end

  test "a raising manifest callback becomes an execution error" do
    assert {:error,
            %Error.ExecutionError{
              phase: :provider_manifest,
              details: %{module: RaisingManifestProvider, exception: RuntimeError}
            }} = Provider.manifest(RaisingManifestProvider)
  end

  test "generated modules fall back to legacy module functions" do
    assert {:ok,
            %{
              actions: [LegacyProvider.Actions.Show],
              sensors: [LegacyProvider.Sensors.Changed],
              plugin: LegacyProvider.Plugin
            }} = Provider.generated_modules(LegacyProvider)

    assert {:ok, %{actions: [LegacyActionsOnlyProvider.Actions.Show], sensors: [], plugin: nil}} =
             Provider.generated_modules(LegacyActionsOnlyProvider)

    assert {:ok, %{actions: [], sensors: [], plugin: nil}} =
             Provider.generated_modules(NoIntegration)
  end

  test "generated modules reject unknown and malformed providers" do
    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: @missing}} =
             Provider.generated_modules(@missing)

    assert {:error, %Error.ValidationError{reason: :unknown_integration, subject: "demo"}} =
             Provider.generated_modules("demo")

    assert {:error,
            %Error.ValidationError{
              reason: :invalid_provider_modules,
              subject: NonMapModulesProvider,
              details: %{returned: "[:not, :a, :map]"}
            }} = Provider.generated_modules(NonMapModulesProvider)
  end
end
