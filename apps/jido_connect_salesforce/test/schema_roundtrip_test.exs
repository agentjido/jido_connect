defmodule Jido.Connect.Salesforce.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Salesforce.Normalizer

  for {normalize, fixture} <- [
        {:sobject_record, "sobject_record"},
        {:contact, "contact_common"},
        {:lead, "lead_common"},
        {:account, "account_common"},
        {:opportunity, "opportunity_common"},
        {:task, "task_common"},
        {:describe_metadata, "describe_metadata"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/salesforce/#{unquote(fixture)}.json")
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
