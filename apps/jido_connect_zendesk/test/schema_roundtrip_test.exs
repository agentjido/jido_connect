defmodule Jido.Connect.Zendesk.Client.Normalizer.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Zendesk.Client.Normalizer

  for {normalize, fixture} <- [
        {:ticket, "ticket_common"},
        {:user, "user_common"},
        {:organization, "organization_common"},
        {:comment, "comment_common"},
        {:group, "group_common"},
        {:pagination, "pagination_common"}
      ] do
    test "#{normalize} retains fixture data across schema validation" do
      payload =
        Path.join(__DIR__, "fixtures/zendesk/#{unquote(fixture)}.json")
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
