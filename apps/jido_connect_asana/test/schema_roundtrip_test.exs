defmodule Jido.Connect.Asana.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Asana.Normalizer

  for {normalize, fixture} <- [
        {:workspace, "workspace_common"},
        {:project, "project_common"},
        {:task, "task_common"},
        {:section, "section_common"},
        {:user, "user_common"},
        {:story, "story_common"},
        {:tag, "tag_common"},
        {:custom_field, "custom_field_common"},
        {:pagination, "pagination_common"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/asana/#{unquote(fixture)}.json")
        |> File.read!()
        |> Jason.decode!()

      assert {:ok, %module{} = record} = Normalizer.unquote(normalize)(payload)
      attributes = Map.from_struct(record)
      assert {:ok, ^record} = Zoi.parse(module.schema(), attributes)
      assert module.new!(attributes) == record
    end
  end
end
