defmodule Jido.Connect.Google.Analytics.ReportValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Analytics.Handlers.Actions.ReportRequest
  alias Jido.Connect.Google.Analytics.Normalizer

  @request %{
    property: "123",
    metrics: ["activeUsers"],
    date_ranges: [%{start_date: "yesterday", end_date: "today"}]
  }

  test "rejects malformed optional fields on otherwise valid requests" do
    assert {:ok, _} = ReportRequest.run_report_input(@request)

    for {key, value} <- [
          date_ranges: [42],
          dimensions: [nil],
          dimensions: 42,
          metrics: [""],
          metrics: [%{}],
          dimension_filter: "invalid",
          metric_filter: 42,
          order_bys: [42],
          order_bys: "bad",
          metric_aggregations: [" "],
          metric_aggregations: 42,
          comparisons: [nil],
          cohort_spec: 42,
          limit: "bad",
          offset: -1,
          keep_empty_rows: "yes",
          return_property_quota: "yes"
        ] do
      assert {:error, _} = ReportRequest.run_report_input(Map.put(@request, key, value))
    end
  end

  test "validates realtime minute range types and bounds" do
    for ranges <- [
          42,
          [nil],
          [%{start_minutes_ago: -1}],
          [%{end_minutes_ago: "bad"}],
          [%{name: "RESERVED_invalid"}]
        ] do
      assert {:error, _} =
               ReportRequest.realtime_report_input(Map.put(@request, :minute_ranges, ranges))
    end
  end

  test "returns normalization errors for invalid reports and metadata" do
    for normalizer <- [
          &Normalizer.metadata/1,
          &Normalizer.report/1,
          &Normalizer.batch_report/1,
          &Normalizer.property_summaries/1,
          &Normalizer.dimension/1,
          &Normalizer.metric/1,
          &Normalizer.property_summary/1
        ] do
      assert {:error, _} = normalizer.(nil)
    end

    for value <- [42, [nil]] do
      assert {:error, _} = Normalizer.metadata(%{"dimensions" => value})
      assert {:error, _} = Normalizer.metadata(%{"metrics" => value})
      assert {:error, _} = Normalizer.batch_report(%{"reports" => value})
      assert {:error, _} = Normalizer.property_summaries(%{"accountSummaries" => value})
    end
  end
end
