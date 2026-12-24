defmodule Jido.Connect.Jido.SensorRuntimeTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Error, JidoSensorRuntime, RuntimeFixtures}

  test "init without a context map starts without a checkpoint" do
    sensor = RuntimeFixtures.sensor_projection()

    assert {:ok, %{checkpoint: nil, context: nil}, [{:schedule, 1_000}]} =
             JidoSensorRuntime.init(sensor, %{repo: "org/repo"}, nil)

    webhook = %{sensor | kind: :webhook, runtime_mode: :metadata_only}
    assert {:ok, %{runtime_mode: :metadata_only}} = JidoSensorRuntime.init(webhook, %{}, %{})
  end

  test "metadata-only sensors reject events and report the event type" do
    sensor = %{
      RuntimeFixtures.sensor_projection()
      | kind: :webhook,
        runtime_mode: :metadata_only
    }

    for {event, type} <- [
          {%URI{}, :struct},
          {%{}, :map},
          {{:push, 1}, :tuple},
          {[1], :list},
          {:push, :atom},
          {"payload", :binary},
          {42, :number},
          {self(), :other}
        ] do
      assert {:error,
              %Error.ExecutionError{
                phase: :webhook_runtime,
                details: %{
                  trigger_id: "demo.repo.changed",
                  kind: :webhook,
                  runtime_mode: :metadata_only,
                  event_type: ^type
                }
              }} = JidoSensorRuntime.handle_event(sensor, event, %{})
    end
  end

  test "poll sensors ignore events other than ticks" do
    sensor = RuntimeFixtures.sensor_projection()
    assert {:ok, %{kept: true}} = JidoSensorRuntime.handle_event(sensor, :other, %{kept: true})
  end
end
