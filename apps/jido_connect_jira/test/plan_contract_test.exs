defmodule Jido.Connect.Jira.PlanContractTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Jira.Input.Plans
  alias Jido.Connect.Jira.PlanSchemas

  test "plan collections bound request sizes and require the source IDs" do
    for schema <- [
          PlanSchemas.issue_sources(),
          PlanSchemas.cross_project_releases(),
          PlanSchemas.custom_fields(),
          PlanSchemas.permissions()
        ] do
      assert %{
               "type" => "array",
               "maxItems" => 100,
               "items" => %{"additionalProperties" => false}
             } = schema
    end

    assert PlanSchemas.issue_sources()["required"] == nil
    assert PlanSchemas.issue_sources()["items"]["required"] == ["type", "value"]
    assert PlanSchemas.scheduling(true)["required"] == ["estimation"]
    refute "estimation" in Map.get(PlanSchemas.scheduling(false), "required", [])
    assert PlanSchemas.exclusion_rules(true)["minProperties"] == 1
    refute Map.has_key?(PlanSchemas.exclusion_rules(false), "minProperties")
  end

  test "plan updates keep validated releases, exclusions, permissions and field settings" do
    input = %{
      exclusion_rules: %{numberOfDaysToShowCompletedIssues: 0, issueIds: [1, 2]},
      cross_project_releases: [%{name: "Fall", releaseIds: [1]}],
      custom_fields: [%{customFieldId: 2, filter: false}],
      permissions: [%{type: "Edit", holder: %{type: "Group", value: "team"}}]
    }

    assert {:ok, normalized} = Plans.update(input)
    assert Map.take(normalized, Map.keys(input)) == input

    for rules <- [
          %{},
          %{issueIds: [1, 1]},
          %{releaseIds: []},
          %{numberOfDaysToShowCompletedIssues: -1}
        ] do
      assert {:error, _} = Plans.update(%{exclusion_rules: rules})
    end
  end
end
