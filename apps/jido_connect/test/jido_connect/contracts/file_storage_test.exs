defmodule Jido.Connect.FileStorageTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.FileStorage
  alias Jido.Connect.FileStorage.{GetRequest, Item, ListRequest, MoveRequest, Page, Permission}

  test "advertises the same versioned contract and stable operation names for every adapter" do
    for operation <- [:list_items, :get_item, :move_item] do
      assert FileStorage.metadata(operation) == %{
               contract: "file_storage.v1",
               operation: Atom.to_string(operation)
             }
    end
  end

  test "published request schemas parse the same defaults and wire inputs as the constructors" do
    for {contract, input} <- [
          {ListRequest, %{"page_size" => ListRequest.max_page_size(), "kind" => "file"}},
          {GetRequest, %{"item_id" => "item"}},
          {MoveRequest, %{"item_id" => "item", "destination_parent_id" => "folder"}}
        ] do
      request = contract.new!(input)
      assert {:ok, ^request} = Zoi.parse(contract.schema(), input)
    end

    assert ListRequest.new!(%{}).page_size == ListRequest.default_page_size()
  end

  test "request constructors validate identifiers, defaults, kinds and page bounds" do
    assert {:ok,
            %ListRequest{
              page_size: 25,
              include_shared: false,
              include_permissions: false,
              trashed: false
            }} =
             ListRequest.new(%{})

    token = " \t+/%=雪 "

    assert {:ok,
            %ListRequest{kind: "folder", page_token: ^token, parent_id: "parent", trashed: true}} =
             ListRequest.new(%{
               "kind" => "folder",
               "page_token" => token,
               "parent_id" => "parent",
               "trashed" => true
             })

    for input <- [%{parent_id: ""}, %{kind: "shortcut"}, %{page_size: 0}, %{page_size: 101}] do
      assert {:error, _} = ListRequest.new(input)
    end

    assert {:ok, %GetRequest{item_id: "item", include_permissions: false}} =
             GetRequest.new(%{item_id: "item"})

    assert {:error, _} = GetRequest.new(%{item_id: ""})

    assert {:ok, %MoveRequest{item_id: "item", destination_parent_id: "folder"}} =
             MoveRequest.new(%{item_id: "item", destination_parent_id: "folder"})

    assert {:error, _} = MoveRequest.new(%{item_id: "item"})
  end

  test "public data round-trips through JSON, including empty pages and projected permissions" do
    permission =
      Permission.new!(%{
        id: "p",
        principal_type: "group",
        email: "docs@example.test",
        role: "editor"
      })

    item =
      Item.new!(%{
        id: "item",
        name: "Notes",
        kind: "file",
        parent_ids: ["folder"],
        description: "Meeting notes",
        icon_url: "https://example.test/icon",
        owners: [%{id: "user-1", display_name: "Owner Example"}],
        permissions: [Map.from_struct(permission)]
      })

    cursor = " +/= "
    page = Page.new!(%{items: [Map.from_struct(item)], next_page_token: cursor})
    wire = page |> Map.from_struct() |> Jason.encode!() |> Jason.decode!()

    assert {:ok, ^page} = Page.new(wire)

    assert [
             %{
               "description" => "Meeting notes",
               "icon_url" => "https://example.test/icon",
               "owners" => [%{"id" => "user-1", "display_name" => "Owner Example"}],
               "permissions" => [%{"role" => "editor"}]
             }
           ] = wire["items"]

    for token <- [nil, "", cursor] do
      assert %Page{items: [], next_page_token: ^token} =
               Page.new!(%{items: [], next_page_token: token})
    end

    for permissions <- [nil, []] do
      assert %Item{permissions: ^permissions} =
               Item.new!(%{id: "folder", name: "Docs", kind: "folder", permissions: permissions})
    end
  end

  test "rejects malformed nested items and permissions" do
    assert {:error, _} = Page.new(%{items: [%{id: "item"}]})

    assert {:error, _} =
             Item.new(%{
               id: "item",
               name: "Notes",
               kind: "file",
               permissions: [%{id: "p", principal_type: "user", role: "superuser"}]
             })
  end
end
