defmodule Jido.Connect.HubSpot.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.HubSpot.Normalizer

  for {normalize, fixture} <- [
        {:contact, "contact_common"},
        {:company, "company_common"},
        {:note, "note_common"},
        {:owner, "owner_common"},
        {:pipeline, "pipeline_common"},
        {:pagination, "pagination_common"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/hubspot/#{unquote(fixture)}.json")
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
