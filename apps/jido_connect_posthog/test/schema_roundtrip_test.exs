defmodule Jido.Connect.PostHog.Client.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.PostHog.Client.Normalizer

  for {normalize, fixture} <- [
        {:event, "event_common"},
        {:person, "person_common"},
        {:feature_flag, "feature_flag_common"},
        {:flag_evaluation, "flag_evaluation_common"},
        {:insight, "insight_common"},
        {:query_result, "query_result_common"},
        {:pagination, "pagination_common"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/posthog/#{unquote(fixture)}.json")
        |> File.read!()
        |> Jason.decode!()

      assert {:ok, %module{} = record} = Normalizer.unquote(normalize)(payload)
      attributes = Map.from_struct(record)
      assert {:ok, ^record} = Zoi.parse(module.schema(), attributes)
      assert module.new!(attributes) == record
    end

    test "#{normalize} rejects a non-object response" do
      assert {:error, _} = Normalizer.unquote(normalize)(nil)
    end
  end
end
