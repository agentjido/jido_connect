defmodule Jido.Connect.Google.Drive.FileStorageTest do
  use ExUnit.Case, async: false

  alias Jido.Connect
  alias Jido.Connect.{Catalog, Error}
  alias Jido.Connect.Catalog.Serializer
  alias Jido.Connect.Google.Drive
  alias Jido.Connect.Google.Drive.Fields

  @metadata_scope "https://www.googleapis.com/auth/drive.metadata.readonly"
  @write_scope "https://www.googleapis.com/auth/drive.file"
  @folder_type "application/vnd.google-apps.folder"

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(
      :jido_connect_google_drive,
      :google_drive_api_base_url,
      "https://drive.test"
    )

    Application.put_env(:jido_connect_google, :google_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn ->
      Application.delete_env(:jido_connect_google_drive, :google_drive_api_base_url)
      Application.delete_env(:jido_connect_google, :google_req_options)
    end)

    :ok
  end

  test "resolves normalized metadata, schemas and generated Actions through the actual catalog" do
    for operation <- ["list_items", "get_item", "move_item"] do
      {tool, descriptor} = lookup(operation)

      assert {:ok, action} = Connect.action(tool.integration_module, tool.id)
      assert action.metadata == %{contract: "file_storage.v1", operation: operation}
      assert descriptor.metadata.contract == "file_storage.v1"
      assert tool.module.operation_id() == tool.id

      wire = descriptor |> Serializer.to_map() |> Jason.encode!() |> Jason.decode!()

      assert %{"contract" => "file_storage.v1", "operation" => ^operation} =
               wire["metadata"]

      if operation == "list_items" do
        assert %{"type" => "boolean", "default" => false} =
                 descriptor.input_json_schema["properties"]["trashed"]

        assert %{"properties" => %{"items" => %{"items" => item}}} = descriptor.output_json_schema
        assert item["additionalProperties"] == false
        assert item["properties"]["kind"]["enum"] == ["file", "folder"]
      end

      if operation == "move_item" do
        assert tool.scopes == [@write_scope]
        assert tool.risk == :write
        assert tool.confirmation == :required_for_ai
      else
        assert tool.scopes == [@metadata_scope]
        assert tool.risk == :read
      end
    end
  end

  test "list defaults to non-trashed root children with the advertised default fields" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files"
      assert conn.query_params["q"] == "'root' in parents and trashed = false"
      assert conn.query_params["pageSize"] == "25"
      assert conn.query_params["spaces"] == "drive"
      assert conn.query_params["supportsAllDrives"] == "false"
      assert conn.query_params["includeItemsFromAllDrives"] == "false"
      assert conn.query_params["fields"] == Fields.file_list_presets().default
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer token"]

      Req.Test.json(conn, %{"files" => [file("folder", @folder_type), file("file")]})
    end)

    assert {:ok,
            %{
              items: [
                %{id: "folder", kind: "folder", parent_ids: [], permissions: nil},
                %{id: "file", kind: "file"}
              ],
              next_page_token: nil
            }} = call("list_items", %{})
  end

  test "lists shared items without a parent and leaves a cursor on an empty page" do
    cursor = " \t+/%=雪 "

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.query_params["q"] == "trashed = false and mimeType = '#{@folder_type}'"
      assert conn.query_params["pageToken"] == cursor
      assert conn.query_params["pageSize"] == "41"
      assert conn.query_params["corpora"] == "user"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["includeItemsFromAllDrives"] == "true"
      assert conn.query_params["fields"] == Fields.file_list_presets().with_permissions
      Req.Test.json(conn, %{"files" => [], "nextPageToken" => cursor})
    end)

    assert {:ok, %{items: [], next_page_token: ^cursor}} =
             call("list_items", %{
               "kind" => "folder",
               "page_token" => cursor,
               "page_size" => 41,
               "include_shared" => true,
               "include_permissions" => true
             })
  end

  test "nested trash and kind filters apply to the entire shared-with-me query" do
    for {include_shared, visibility} <- [
          {false, "'project' in parents"},
          {true, "('project' in parents or sharedWithMe = true)"}
        ],
        trashed <- [false, true] do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.query_params["q"] ==
                 "#{visibility} and trashed = #{trashed} and mimeType = '#{@folder_type}'"

        assert conn.query_params["supportsAllDrives"] == "true"
        assert conn.query_params["includeItemsFromAllDrives"] == "true"
        folder = Map.put(file("folder", @folder_type), "trashed", trashed)
        Req.Test.json(conn, %{"files" => [folder]})
      end)

      assert {:ok, %{items: [%{id: "folder", kind: "folder", trashed: ^trashed}]}} =
               call("list_items", %{
                 parent_id: "project",
                 include_shared: include_shared,
                 trashed: trashed,
                 kind: "folder"
               })
    end
  end

  test "list projects optional descriptions, icons and neutral owner summaries" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.query_params["fields"] == Fields.file_list_presets().default

      item =
        Map.merge(file("summary"), %{
          "description" => "Meeting notes",
          "iconLink" => "https://drive.test/icon",
          "owners" => [
            %{
              "permissionId" => "owner-id",
              "displayName" => "Owner Example",
              "emailAddress" => "owner@example.test",
              "photoLink" => "https://drive.test/avatar",
              "kind" => "drive#user",
              "me" => true
            }
          ]
        })

      Req.Test.json(conn, %{"files" => [item, file("plain")]})
    end)

    assert {:ok,
            %{
              items: [
                %{
                  description: "Meeting notes",
                  icon_url: "https://drive.test/icon",
                  owners: [owner]
                },
                %{description: nil, icon_url: nil, owners: []}
              ]
            }} = call("list_items", %{})

    assert owner == %{
             id: "owner-id",
             display_name: "Owner Example",
             email: "owner@example.test",
             avatar_url: "https://drive.test/avatar"
           }
  end

  test "quotes stay inside the parent literal, including adjacent backslashes" do
    # Exhaustively check short combinations around both Drive escape characters.
    alphabet = ["a", "'", "\\", " "]

    for left <- alphabet, middle <- alphabet, right <- alphabet do
      parent = left <> middle <> right <> "' or trashed = true"

      Req.Test.expect(__MODULE__, fn conn ->
        query = conn.query_params["q"]
        assert conn.query_params["pageToken"] == ""

        [_, literal] =
          Regex.run(~r/^\('((?:\\.|[^'\\])*)' in parents or sharedWithMe = true\)/, query)

        assert Regex.replace(~r/\\(['\\])/, literal, "\\1") == parent
        assert String.ends_with?(query, " and trashed = false and mimeType != '#{@folder_type}'")
        Req.Test.json(conn, %{"files" => [], "nextPageToken" => ""})
      end)

      assert {:ok, %{items: [], next_page_token: ""}} =
               call("list_items", %{
                 parent_id: parent,
                 kind: "file",
                 page_token: "",
                 include_shared: true
               })
    end
  end

  test "get projects neutral ACL principals, roles and limitations" do
    permissions = [
      %{
        "id" => "p1",
        "type" => "user",
        "role" => "reader",
        "emailAddress" => "reader@example.test",
        "deleted" => true,
        "expirationTime" => "2030-01-03T00:00:00Z"
      },
      %{"id" => "p2", "type" => "group", "role" => "writer"},
      %{"id" => "p3", "type" => "domain", "role" => "commenter", "domain" => "example.test"},
      %{"id" => "p4", "type" => "anyone", "role" => "reader", "allowFileDiscovery" => false},
      %{"id" => "p5", "type" => "future-type", "role" => "future-role"}
    ]

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v3/files/folder"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["fields"] == Fields.file_presets().with_permissions

      Req.Test.json(
        conn,
        file("folder", @folder_type)
        |> Map.put("permissions", permissions)
        |> Map.put("parents", ["root-id"])
      )
    end)

    assert {:ok, %{item: %{id: "folder", kind: "folder", parent_ids: ["root-id"]} = item}} =
             call("get_item", %{item_id: "folder", include_permissions: true})

    assert [
             %{
               id: "p1",
               principal_type: "user",
               role: "viewer",
               email: "reader@example.test",
               deleted: true,
               expires_at: "2030-01-03T00:00:00Z"
             },
             %{id: "p2", principal_type: "group", role: "editor"},
             %{id: "p3", principal_type: "domain", role: "commenter", domain: "example.test"},
             %{id: "p4", principal_type: "anyone", role: "viewer", discoverable: false},
             %{id: "p5", principal_type: "unknown", role: "unknown"}
           ] = item.permissions
  end

  test "distinguishes unrequested, unavailable and explicitly empty ACLs" do
    for {include?, body, permissions} <- [
          {false, %{"permissions" => []}, nil},
          {true, %{"driveId" => "shared-drive"}, nil},
          {true, %{"permissions" => []}, []}
        ] do
      Req.Test.expect(__MODULE__, &Req.Test.json(&1, Map.merge(file("f"), body)))

      assert {:ok, %{item: %{permissions: ^permissions}}} =
               call("get_item", %{item_id: "f", include_permissions: include?})
    end
  end

  test "move replaces old parents, handles parentless items and keeps an existing destination" do
    for {parents, add, remove} <- [
          {["old-a", "old-b"], "folder", "old-a,old-b"},
          {[], "folder", nil},
          {["folder", "old"], nil, "old"}
        ] do
      expect_get("file", Map.put(file("file"), "parents", parents))
      expect_get("root", file("folder", @folder_type))

      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.method == "PATCH"
        assert conn.request_path == "/v3/files/file"
        assert conn.query_params["addParents"] == add
        assert conn.query_params["removeParents"] == remove
        assert conn.query_params["supportsAllDrives"] == "true"
        assert conn.query_params["fields"] == Fields.file_presets().default
        Req.Test.json(conn, Map.put(file("file"), "parents", ["folder"]))
      end)

      assert {:ok, %{item: %{id: "file", parent_ids: ["folder"], permissions: nil}}} =
               move("root")
    end
  end

  test "same effective parent is a read-only no-op" do
    source =
      Map.merge(file("file"), %{
        "parents" => ["folder"],
        "owners" => [%{"emailAddress" => "owner@example.test"}]
      })

    expect_get("file", source)
    expect_get("folder", file("folder", @folder_type))

    assert {:ok, %{item: %{parent_ids: ["folder"], owners: []}}} = move("folder")
  end

  test "move rejects non-folder and trashed destinations before patching" do
    for destination <- [file("target"), Map.put(file("target", @folder_type), "trashed", true)] do
      expect_get("file", file("file"))
      expect_get("target", destination)

      assert {:error, %Error.ValidationError{reason: :invalid_destination_parent}} =
               move("target")
    end
  end

  test "move rejects making a folder its own parent" do
    expect_get("file", file("file", @folder_type))
    expect_get("root", file("file", @folder_type))

    assert {:error, %Error.ValidationError{reason: :invalid_destination_parent}} = move("root")
  end

  test "move requires write scope and confirmation for AI actors before calling Drive" do
    input = %{item_id: "file", destination_parent_id: "folder"}
    assert {:error, %{missing_scopes: [@write_scope]}} = call("move_item", input)

    {tool, _descriptor} = lookup("move_item")
    opts = runtime_opts(@write_scope)
    opts = Keyword.update!(opts, :context, &%{&1 | actor: %{type: :agent, id: "agent"}})

    assert {:error, %{reason: :execution_authorization_required}} =
             Catalog.call_tool(
               tool.id,
               input,
               [modules: [Drive], direct_mutation_mode: :deny] ++ opts
             )
  end

  test "move stops when a lookup fails and preserves shared-drive update errors" do
    expect_get("file", error("notFound"), 404)
    assert {:error, %{status: 404}} = move("folder")

    expect_get("file", file("file"))
    expect_get("folder", error("notFound"), 404)
    assert {:error, %{status: 404}} = move("folder")

    expect_get("file", file("file"))
    expect_get("folder", Map.put(file("folder", @folder_type), "driveId", "shared-drive"))

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.method == "PATCH"

      conn
      |> Plug.Conn.put_status(403)
      |> Req.Test.json(error("teamDrivesFolderMoveInNotSupported"))
    end)

    assert {:error, %{status: 403}} = move("folder")
  end

  test "the generated Action invokes the same contract with no provider-shaped inputs" do
    {tool, _descriptor} = lookup("get_item")
    expect_get("f", file("f"))

    assert {:ok, %{item: %{id: "f", kind: "file", permissions: nil}}} =
             tool.module.run(%{item_id: "f"}, Map.new(runtime_opts(@metadata_scope)))
  end

  defp move(destination),
    do: call("move_item", %{item_id: "file", destination_parent_id: destination}, @write_scope)

  defp call(operation, input, scope \\ @metadata_scope) do
    {tool, _descriptor} = lookup(operation)
    Catalog.call_tool(tool.id, input, [modules: [Drive]] ++ runtime_opts(scope))
  end

  defp lookup(operation) do
    Catalog.tools(modules: [Drive], resource: :file_storage, type: :action)
    |> Enum.find_value(fn tool ->
      {:ok, descriptor} = Catalog.describe_tool(tool.id, modules: [tool.integration_module])

      if descriptor.metadata[:contract] == "file_storage.v1" and
           descriptor.metadata[:operation] == operation,
         do: {tool, descriptor}
    end)
  end

  defp runtime_opts(scope) do
    connection =
      Connect.Connection.new!(%{
        id: "conn",
        provider: :google,
        profile: :user,
        tenant_id: "tenant",
        owner_type: :app_user,
        owner_id: "user",
        status: :connected,
        scopes: [scope]
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant",
        actor: %{id: "user", type: :user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.new!(%{
        connection_id: "conn",
        provider: :google,
        profile: :user,
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        fields: %{access_token: "token"},
        scopes: [scope]
      })

    [context: context, credential_lease: lease]
  end

  defp expect_get(id, body, status \\ 200) do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/#{id}"
      assert conn.query_params["supportsAllDrives"] == "true"
      conn |> Plug.Conn.put_status(status) |> Req.Test.json(body)
    end)
  end

  defp file(id, mime_type \\ "application/pdf"),
    do: %{"id" => id, "name" => id, "mimeType" => mime_type}

  defp error(reason),
    do: %{"error" => %{"message" => reason, "errors" => [%{"reason" => reason}]}}
end
