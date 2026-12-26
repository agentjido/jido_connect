defmodule Jido.Connect.MicrosoftSharepoint.FilterTest do
  use ExUnit.Case, async: true
  alias Jido.Connect.MicrosoftSharepoint.Query

  test "filters escape quotes and keep false values" do
    filter = %{filter_field: "Title", filter_operator: "startswith", filter_value: "O'Neil"}
    assert {:ok, %{"$filter": "startswith(fields/Title,'O''Neil')"}} = Query.item_params(filter)

    assert {:ok, %{"$filter": "fields/Active eq false"}} =
             Query.item_params(%{
               filter_field: "Active",
               filter_operator: "eq",
               filter_value: false
             })
  end

  test "rejects incomplete filter expressions" do
    assert {:error, %{key: :filter_field}} = Query.item_params(%{filter_value: 1})
    assert {:error, %{key: :filter_operator}} = Query.item_params(%{filter_field: "Title"})

    assert {:error, %{key: :filter_value}} =
             Query.item_params(%{filter_field: "Title", filter_operator: "eq"})
  end

  test "rejects blank and oversized change tokens and entity tags" do
    for token <- ["  ", String.duplicate("a", 4097)] do
      assert {:error, %{key: :token}} = Query.delta_params(%{token: token})
      assert {:error, %{key: :etag}} = Query.etag(token)
    end
  end

  test "validates write field names before submitting the request" do
    assert {:ok, %{"Title" => "test"}} = Query.write_fields(%{Title: "test"})
    assert {:error, %{key: :fields}} = Query.write_fields(%{"bad field" => true})
    assert {:error, %{key: :fields}} = Query.write_fields(%{})
  end
end
