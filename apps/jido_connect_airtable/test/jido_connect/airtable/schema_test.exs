defmodule Jido.Connect.Airtable.SchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Airtable.{Attachment, Base, Comment, Field, Pagination, Record, Table, View}

  for {module, key} <- [
        {Attachment, :attachment_id},
        {Base, :base_id},
        {Comment, :comment_id},
        {Field, :field_id},
        {Record, :record_id},
        {Table, :table_id},
        {View, :view_id}
      ] do
    test "#{inspect(module)} requires #{key} and defaults metadata to an empty map" do
      module = unquote(module)
      key = unquote(key)
      fields = %{key => "example"}
      assert {:error, [_ | _]} = module.new(%{})

      assert {:ok, %{^key => "example", metadata: %{}} = value} =
               Zoi.parse(module.schema(), fields)

      assert value.metadata == %{}
      assert module.new!(fields) == value
    end
  end

  test "a missing offset indicates the last page" do
    assert {:ok, %Pagination{offset: nil} = page} = Zoi.parse(Pagination.schema(), %{})
    assert Pagination.new!(%{}) == page
  end
end
