defmodule Jido.Connect.Linear.Client.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Linear.Client.Normalizer

  for {normalize, fixture} <- [
        {:issue, "issue_common"},
        {:team, "team_common"},
        {:user, "user_common"},
        {:state, "state_common"},
        {:label, "label_common"},
        {:comment, "comment_common"},
        {:pagination, "pagination_common"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/linear/#{unquote(fixture)}.json")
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
