defmodule Jido.Connect.Things.BoundaryTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Things.{State, WriteWire}
  alias Jido.Connect.Things.State.Value
  alias Jido.Connect.Things.WriteWire.Validation

  @id "VJ1edXTP9q3PmFDUuy8EQh"
  @timestamp 1_770_000_000.25

  test "history decoding rejects invalid scalar and reference values" do
    assert :error = Value.boolean("true")
    assert :error = Value.integer(1.5)
    assert :error = Value.string(42)
    assert {:ok, false} = Value.evening(0)
    assert :error = Value.evening(2)
    assert :error = Value.enum(%{0 => :inbox}).(1)
    assert :error = Value.timestamp(:never)
    assert :error = Value.timestamp(1_000_000_000_000_000)
    assert :error = Value.identifiers([nil])
    assert :error = Value.identifiers(nil)
    assert {:ok, nil} = Value.any(nil)
    assert {%{}, []} = Value.field({%{}, []}, %{"a" => nil}, "a", :attr, &Value.string/1)
    assert {%{}, [_]} = Value.field({%{}, []}, %{"a" => false}, "a", :attr, &Value.string/1)
  end

  test "a history fold detects invalid indices and retains malformed tombstone issues" do
    assert {:error, _} = State.apply_page(State.new(), nil, 0)
    assert {:error, _} = State.finish(State.new(), -1)
    assert {:error, _} = State.finish(State.new(), 1)

    deletes =
      for entity <- ~w(Task6 Tag4 ChecklistItem3 Area3), do: %{@id => %{"e" => entity, "t" => 2}}

    tombstones =
      for target <- [nil, "unsafe", @id],
          do: %{@id => %{"e" => "Tombstone2", "p" => %{"dloid" => target}}}

    assert {:ok, state} = State.apply_page(State.new(), deletes ++ tombstones, 0)
    assert state.last_server_index == 7
    refute state.write_safe?
    assert MapSet.member?(state.tombstones, @id)
  end

  test "write validation checks timestamps, text encodings and reference collections" do
    assert {:ok, 1.0} = Validation.timestamp(1)
    assert {:error, _} = Validation.timestamp(0)
    assert {:error, _} = Validation.timestamp(nil)
    assert {:ok, seconds} = Validation.nullable_date(~D[2026-05-10])
    assert is_number(seconds)
    assert {:error, _} = Validation.nullable_date("bad-date")
    assert {:error, _} = Validation.nullable_date(false)

    for text <- ["", <<255>>, "bad\0", "too\nlong", nil] do
      assert {:error, _} = Validation.title(text)
    end

    for ids <- [nil, ["invalid"], [@id, @id]] do
      assert {:error, _} = Validation.identifiers(ids, :tags, 1)
    end
  end

  test "invalid updates do not produce a write operation" do
    for attrs <- [
          %{title: ""},
          %{notes: false},
          %{schedule: "bad-date"},
          %{tag_ids: ["invalid"]},
          %{in_trash: "false"},
          %{deadline: :bad},
          %{status: :unknown},
          %{area_ids: [@id], project_ids: [@id]},
          %{heading_ids: [@id]}
        ] do
      assert {:error, _} = WriteWire.update(@id, attrs, @timestamp)
    end

    for attrs <- [%{area_id: false}, %{area_id: @id, project_id: @id}, %{heading_id: @id}] do
      assert {:error, _} =
               WriteWire.create_task(
                 @id,
                 Map.put(attrs, :title, "Example"),
                 @timestamp,
                 ~D[2026-05-10]
               )
    end
  end
end
