defmodule Jido.Connect.Google.Drive.ClientTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Google.Drive.{
    About,
    Change,
    Channel,
    Client,
    Comment,
    Fields,
    File,
    Folder,
    Permission,
    Reply,
    Revision,
    SharedDrive
  }

  alias Jido.Connect.Google.TestSupport.ConnectorContracts
  alias Jido.Connect.TestSupport.LiveSmoke

  # The starred file and its unstarred twin of the test account, and the query
  # the live test listed them with, one file per page.
  @starred_file_id "1JphxvbpUOuOhN326OEz9UnJqtAy99n4l"
  @unstarred_file_id "1cihn1Qw5ruqogYtAdjOkPWeA3f2KhwK-"
  @selection_query "'18wQ5cSzJVV4Hpxmx_okyZi1-Oo1T10wy' in parents and trashed = false " <>
                     "and (name = 'jcl-live starred.txt' or name = 'jcl-live unstarred.txt')"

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
  end

  # Drive sent `modifiedTime` for both files of the recorded listing. This test
  # removes it from the unstarred file on the first page, so the first file has
  # no modification time and the starred file on the second page keeps its own.
  test "lists files" do
    first_page =
      update_in(
        LiveSmoke.fixture!(:google_drive, "files_list_starred"),
        ["files", Access.at(0)],
        &Map.delete(&1, "modifiedTime")
      )

    final_page = LiveSmoke.fixture!(:google_drive, "files_list_starred.2")
    page_token = first_page["nextPageToken"]

    for {body, expected_page_token} <- [{first_page, nil}, {final_page, page_token}] do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.method == "GET"
        assert conn.request_path == "/v3/files"
        assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        assert conn.query_params["q"] == @selection_query
        assert conn.query_params["pageSize"] == "1"
        assert conn.query_params["spaces"] == "drive"
        assert conn.query_params["pageToken"] == expected_page_token
        assert conn.query_params["fields"] == Fields.file_list()
        refute Map.has_key?(conn.query_params, "alt")

        Req.Test.json(conn, body)
      end)
    end

    input = %{query: @selection_query, page_size: 1, spaces: "drive"}

    assert {:ok, %{files: [%File{} = unstarred], next_page_token: ^page_token}} =
             Client.list_files(input, "token")

    assert {:ok, %{files: [%File{} = starred]} = final} =
             Client.list_files(Map.put(input, :page_token, page_token), "token")

    refute Map.has_key?(final, :next_page_token)

    assert %File{
             file_id: @unstarred_file_id,
             starred?: false,
             created_time: "2026-10-30T15:29:47.460Z",
             modified_time: nil
           } = unstarred

    assert %File{
             file_id: @starred_file_id,
             starred?: true,
             modified_time: "2026-10-30T15:29:45.332Z"
           } = starred
  end

  test "passes permission-aware file fields and normalizes embedded permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files"
      assert conn.query_params["fields"] == Fields.file_list_with_permissions()
      assert conn.query_params["includePermissionsForView"] == "published"

      Req.Test.json(conn, %{
        "files" => [
          %{
            "id" => "file123",
            "name" => "Budget.pdf",
            "mimeType" => "application/pdf",
            "permissions" => [
              %{
                "id" => "perm123",
                "type" => "user",
                "role" => "reader",
                "emailAddress" => "reader@example.com"
              }
            ]
          }
        ]
      })
    end)

    assert {:ok, %{files: [%File{} = file]}} =
             Client.list_files(
               %{
                 fields: Fields.file_list_with_permissions(),
                 include_permissions_for_view: "published"
               },
               "token"
             )

    assert [
             %Permission{
               permission_id: "perm123",
               type: "user",
               role: "reader",
               email_address: "reader@example.com"
             }
           ] = file.permissions
  end

  test "returns provider errors for malformed Drive list items" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files"

      Req.Test.json(conn, %{
        "files" => [
          %{"name" => "Budget.pdf"}
        ]
      })
    end)

    assert {:error,
            %Jido.Connect.Error.ProviderError{
              provider: :google,
              reason: :invalid_response
            }} = Client.list_files(%{}, "token")
  end

  test "gets file metadata" do
    assert "starred" in String.split(Fields.file_metadata(), ",")
    assert "modifiedTime" in String.split(Fields.file_metadata(), ",")

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/#{@starred_file_id}"
      assert conn.query_params["fields"] == Fields.file_metadata()
      refute Map.has_key?(conn.query_params, "alt")

      Req.Test.json(conn, LiveSmoke.fixture!(:google_drive, "file_get_starred"))
    end)

    assert {:ok, %File{} = file} =
             Client.get_file(%{file_id: @starred_file_id, supports_all_drives: false}, "token")

    assert file.file_id == @starred_file_id
    assert file.name == "jcl-live starred.txt"
    assert file.starred? == true
    assert file.modified_time == "2026-10-30T15:29:45.332Z"
  end

  test "gets Drive about metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/about"
      assert conn.query_params["fields"] =~ "storageQuota"

      Req.Test.json(conn, %{
        "kind" => "drive#about",
        "user" => %{"emailAddress" => "owner@example.com"},
        "storageQuota" => %{"limit" => "1000", "usage" => "25"},
        "maxUploadSize" => "12345"
      })
    end)

    assert {:ok, %About{} = about} = Client.get_about(%{}, "token")
    assert about.user == %{"emailAddress" => "owner@example.com"}
    assert about.storage_quota == %{"limit" => "1000", "usage" => "25"}
    assert about.max_upload_size == "12345"
    assert about.metadata.kind == "drive#about"
  end

  test "passes custom get file fields unchanged" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params["fields"] == Fields.file_with_permissions()
      assert conn.query_params["includePermissionsForView"] == "published"

      Req.Test.json(conn, %{
        "id" => "file123",
        "name" => "Budget.pdf",
        "permissions" => [
          %{
            "id" => "perm123",
            "type" => "anyone",
            "role" => "reader",
            "allowFileDiscovery" => false
          }
        ]
      })
    end)

    assert {:ok, %File{} = file} =
             Client.get_file(
               %{
                 file_id: "file123",
                 fields: Fields.file_with_permissions(),
                 include_permissions_for_view: "published"
               },
               "token"
             )

    assert [%Permission{permission_id: "perm123", type: "anyone", role: "reader"}] =
             file.permissions
  end

  test "returns provider errors for malformed Drive single-object responses" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123"

      Req.Test.json(conn, %{
        "name" => "Budget.pdf"
      })
    end)

    assert {:error,
            %Jido.Connect.Error.ProviderError{
              provider: :google,
              reason: :invalid_response
            }} = Client.get_file(%{file_id: "file123"}, "token")
  end

  test "creates file metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "name" => "Notes",
               "mimeType" => "text/plain",
               "parents" => ["folder123"]
             }

      Req.Test.json(conn, %{
        "id" => "created123",
        "name" => "Notes",
        "mimeType" => "text/plain",
        "parents" => ["folder123"]
      })
    end)

    assert {:ok, %File{} = file} =
             Client.create_file(
               %{name: "Notes", mime_type: "text/plain", parents: ["folder123"]},
               "token"
             )

    assert file.file_id == "created123"
    assert file.parents == ["folder123"]
  end

  test "uploads plain text files with multipart metadata and content" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/upload/drive/v3/files"
      assert conn.query_params["uploadType"] == "multipart"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["fields"] == "id,name,mimeType,parents"

      [content_type] = Plug.Conn.get_req_header(conn, "content-type")
      assert content_type =~ "multipart/related; boundary="

      {:ok, body, conn} = Plug.Conn.read_body(conn)
      boundary = content_type |> String.split("boundary=") |> List.last()

      assert body =~ "--#{boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n"
      assert body =~ ~s("name":"report.txt")
      assert body =~ ~s("mimeType":"text/plain")
      assert body =~ ~s("parents":["folder123"])
      assert body =~ ~s("description":"Quarterly report")
      assert body =~ "\r\n--#{boundary}\r\nContent-Type: text/plain\r\n\r\nhello\r\n"
      assert body =~ "\r\n--#{boundary}--\r\n"

      Req.Test.json(conn, %{
        "id" => "uploaded123",
        "name" => "report.txt",
        "mimeType" => "text/plain",
        "parents" => ["folder123"]
      })
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(
               %{
                 name: "report.txt",
                 content: "hello",
                 mime_type: "text/plain",
                 parents: ["folder123"],
                 description: "Quarterly report",
                 fields: "id,name,mimeType,parents",
                 supports_all_drives: true
               },
               "token"
             )

    assert file.file_id == "uploaded123"
    assert file.parents == ["folder123"]
  end

  test "adds required file response fields to upload projections" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.query_params["fields"] == "id,name"

      {:ok, body, conn} = Plug.Conn.read_body(conn)
      assert body =~ "Content-Type: application/octet-stream\r\n\r\nhello\r\n"

      Req.Test.json(conn, %{"id" => "uploaded123", "name" => "report.txt"})
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(%{name: "report.txt", content: "hello", fields: "id"}, "token")

    assert file.file_id == "uploaded123"
    assert file.name == "report.txt"
  end

  test "preserves nested upload response field selectors" do
    fields = "owners(displayName,emailAddress),lastModifyingUser(displayName,emailAddress)"

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.query_params["fields"] == "id,name,#{fields}"

      Req.Test.json(conn, %{"id" => "uploaded123", "name" => "report.txt"})
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(%{name: "report.txt", content: "hello", fields: fields}, "token")

    assert file.file_id == "uploaded123"
  end

  test "preserves configured proxy path prefixes for uploads" do
    Application.put_env(
      :jido_connect_google_drive,
      :google_drive_api_base_url,
      "https://drive.test/googleapis/drive"
    )

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/googleapis/upload/drive/v3/files"

      Req.Test.json(conn, %{"id" => "uploaded123", "name" => "report.txt"})
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(%{name: "report.txt", content: "hello"}, "token")

    assert file.file_id == "uploaded123"
  end

  test "uploads binary content unchanged" do
    binary = <<0, 1, 2, 255, 10, 13>>

    Req.Test.stub(__MODULE__, fn conn ->
      [content_type] = Plug.Conn.get_req_header(conn, "content-type")
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      boundary = content_type |> String.split("boundary=") |> List.last()

      assert body =~ "\r\n--#{boundary}\r\nContent-Type: image/png\r\n\r\n" <> binary <> "\r\n"

      Req.Test.json(conn, %{
        "id" => "image123",
        "name" => "image.png",
        "mimeType" => "image/png"
      })
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(
               %{name: "image.png", content: binary, mime_type: "image/png"},
               "token"
             )

    assert file.file_id == "image123"
  end

  test "uploads exactly 5,242,880 bytes, the multipart limit, unchanged" do
    # Every byte value, 20,480 times: the content of the recorded live upload.
    content = :binary.copy(:binary.list_to_bin(Enum.to_list(0..255)), 20_480)

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/upload/drive/v3/files"

      ["multipart/related; boundary=" <> boundary] =
        Plug.Conn.get_req_header(conn, "content-type")

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert [_metadata, media] =
               String.split(body, "Content-Type: application/octet-stream\r\n\r\n", parts: 2)

      # Compared by digest, so a mismatch does not print 5 MiB.
      assert :crypto.hash(:sha256, media) ==
               :crypto.hash(:sha256, content <> "\r\n--#{boundary}--\r\n")

      Req.Test.json(conn, LiveSmoke.fixture!(:google_drive, "file_upload"))
    end)

    assert {:ok, %File{} = file} =
             Client.upload_file(%{name: "jcl-live upload.bin", content: content}, "token")

    assert file.size == 5_242_880
    assert file.md5_checksum == Base.encode16(:crypto.hash(:md5, content), case: :lower)
  end

  test "rejects multipart uploads larger than 5 MiB before sending a request" do
    content = :binary.copy(<<0>>, 5 * 1024 * 1024 + 1)

    assert {:error,
            %Jido.Connect.Error.ValidationError{
              reason: :upload_too_large,
              subject: :content,
              details: %{actual_bytes: 5_242_881, max_bytes: 5_242_880}
            } = error} = Client.upload_file(%{name: "large.bin", content: content}, "token")

    assert error.message =~ "5,242,880 bytes"
    assert error.message =~ "larger files are not supported"
  end

  test "rejects invalid upload MIME types before sending a request" do
    assert {:error,
            %Jido.Connect.Error.ValidationError{
              reason: :invalid_mime_type,
              subject: :mime_type
            }} =
             Client.upload_file(
               %{
                 name: "report.txt",
                 content: "hello",
                 mime_type: "text/plain\r\nx-injected: true"
               },
               "token"
             )

    assert {:error,
            %Jido.Connect.Error.ValidationError{
              reason: :invalid_mime_type,
              subject: :mime_type
            }} =
             Client.upload_file(
               %{name: "report.txt", content: "hello", mime_type: "*/*"},
               "token"
             )
  end

  test "rejects Google Workspace upload MIME types before sending a request" do
    assert {:error,
            %Jido.Connect.Error.ValidationError{
              reason: :unsupported_mime_type,
              subject: :mime_type
            }} =
             Client.upload_file(
               %{
                 name: "report",
                 content: "hello",
                 mime_type: "application/vnd.google-apps.document"
               },
               "token"
             )
  end

  test "creates folders" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "name" => "Reports",
               "mimeType" => "application/vnd.google-apps.folder",
               "parents" => ["root"]
             }

      Req.Test.json(conn, %{
        "id" => "folder456",
        "name" => "Reports",
        "mimeType" => "application/vnd.google-apps.folder",
        "parents" => ["root"]
      })
    end)

    assert {:ok, %Folder{} = folder} =
             Client.create_folder(%{name: "Reports", parents: ["root"]}, "token")

    assert folder.folder_id == "folder456"
    assert folder.parents == ["root"]
  end

  test "copies files" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files/file123/copy"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "name" => "Budget Copy.pdf",
               "parents" => ["folder123"]
             }

      Req.Test.json(conn, %{
        "id" => "copy123",
        "name" => "Budget Copy.pdf",
        "mimeType" => "application/pdf",
        "parents" => ["folder123"]
      })
    end)

    assert {:ok, %File{} = file} =
             Client.copy_file(
               %{file_id: "file123", name: "Budget Copy.pdf", parents: ["folder123"]},
               "token"
             )

    assert file.file_id == "copy123"
    assert file.name == "Budget Copy.pdf"
  end

  test "updates files" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params["addParents"] == "folder456"
      assert conn.query_params["removeParents"] == "folder123"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"name" => "Renamed.pdf"}

      Req.Test.json(conn, %{
        "id" => "file123",
        "name" => "Renamed.pdf",
        "mimeType" => "application/pdf",
        "parents" => ["folder456"]
      })
    end)

    assert {:ok, %File{} = file} =
             Client.update_file(
               %{
                 file_id: "file123",
                 name: "Renamed.pdf",
                 add_parents: "folder456",
                 remove_parents: "folder123"
               },
               "token"
             )

    assert file.name == "Renamed.pdf"
    assert file.parents == ["folder456"]
  end

  test "exports Google Workspace files" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/export"
      assert conn.query_params["mimeType"] == "text/csv"
      assert Plug.Conn.get_req_header(conn, "accept") == ["text/csv"]

      conn
      |> Plug.Conn.put_resp_content_type("text/csv")
      |> Plug.Conn.resp(200, "name,total\nBudget,10\n")
    end)

    assert {:ok, content} =
             Client.export_file(%{file_id: "file123", mime_type: "text/csv"}, "token")

    assert content.file_id == "file123"
    assert content.mime_type == "text/csv"
    assert content.content == "name,total\nBudget,10\n"
    assert content.encoding == "utf-8"
    assert content.binary == false
  end

  # Drive sends an Apps Script project's JSON export as
  # application/vnd.google-apps.script+json, a type Req would decode into a
  # map.
  test "exports an Apps Script project as the bytes Drive sent" do
    recorded = recorded_download!("file_export_apps_script")
    body = recorded["body"]

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.request_path == "/v3/files/file123/export"
      assert conn.query_params["mimeType"] == "application/vnd.google-apps.script+json"

      replay_download(conn, recorded, body)
    end)

    assert {:ok, content} =
             Client.export_file(
               %{file_id: "file123", mime_type: "application/vnd.google-apps.script+json"},
               "token"
             )

    assert content == %{
             file_id: "file123",
             mime_type: "application/vnd.google-apps.script+json",
             size: byte_size(body),
             content: body,
             encoding: "utf-8",
             binary: false
           }
  end

  test "downloads binary files" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params["alt"] == "media"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert Plug.Conn.get_req_header(conn, "accept") == ["*/*"]

      # Plug appends `; charset=utf-8`, which the MIME type drops.
      conn
      |> Plug.Conn.put_resp_content_type("application/pdf")
      |> Plug.Conn.resp(200, <<0, 1, 2>>)
    end)

    assert {:ok, content} =
             Client.download_file(%{file_id: "file123", supports_all_drives: true}, "token")

    assert content.file_id == "file123"
    assert content.mime_type == "application/pdf"
    assert content.content_base64 == "AAEC"
    assert content.size == 3
    assert content.encoding == "base64"
    assert content.binary == true
  end

  test "downloads a recording's MP4 bytes as base64 with their byte count" do
    # The recorded download of the test meeting's MP4 keeps its headers and
    # byte count but not its bytes. The body here is the head of an MP4 file:
    # an `ftyp` box whose size field begins with NUL bytes, then a `free` box
    # that holds "ä", two bytes but one character.
    recorded = recorded_download!("file_download_recording")
    ftyp = <<0, 0, 0, 24, "ftyp", "isom", 0, 0, 2, 0, "isom", "mp41">>
    body = ftyp <> <<0, 0, 0, 10, "free", 0xC3, 0xA4>>

    # Valid UTF-8, so only the NUL bytes keep it out of `content`.
    assert String.valid?(body)
    assert String.length(body) < byte_size(body)

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params["alt"] == "media"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert Plug.Conn.get_req_header(conn, "accept") == ["*/*"]

      replay_download(conn, recorded, body)
    end)

    assert {:ok, content} =
             Client.download_file(%{file_id: "file123", supports_all_drives: true}, "token")

    assert content.file_id == "file123"
    assert content.mime_type == "video/mp4"
    assert Base.decode64!(content.content_base64) == body
    assert content.size == byte_size(body)
    assert content.encoding == "base64"
    assert content.binary == true
    refute Map.has_key?(content, :content)
  end

  test "downloads a UTF-8 text file unchanged with its byte count" do
    recorded = recorded_download!("file_download")
    body = recorded["body"]

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params == %{"alt" => "media"}

      replay_download(conn, recorded, body)
    end)

    assert {:ok, content} = Client.download_file(%{file_id: "file123"}, "token")

    assert content.mime_type == "text/plain"
    assert content.content == body
    assert content.size == byte_size(body)
    assert content.encoding == "utf-8"
    assert content.binary == false
    refute Map.has_key?(content, :content_base64)
  end

  # Drive sent both JSON files as `application/json`. Their bytes change when
  # they are decoded and encoded again, so only the recorded bytes match.
  for kind <- ["object", "array"] do
    test "downloads a JSON #{kind} file as its exact bytes with their byte count" do
      recorded = recorded_download!("file_download_json_#{unquote(kind)}")
      body = recorded["body"]
      [content_length] = recorded["headers"]["content-length"]

      refute Jason.encode!(Jason.decode!(body)) == body

      Req.Test.stub(__MODULE__, fn conn ->
        assert conn.request_path == "/v3/files/file123"
        assert conn.query_params == %{"alt" => "media"}

        replay_download(conn, recorded, body)
      end)

      assert {:ok, content} = Client.download_file(%{file_id: "file123"}, "token")

      assert content == %{
               file_id: "file123",
               mime_type: "application/json",
               size: String.to_integer(content_length),
               content: body,
               encoding: "utf-8",
               binary: false
             }
    end
  end

  test "a failed download keeps Google's error message" do
    recorded = recorded_download!("file_download_not_found")
    %{"error" => %{"message" => message}} = recorded["body"]

    Req.Test.stub(__MODULE__, fn conn ->
      replay_download(conn, recorded, Jason.encode!(recorded["body"]))
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
             Client.download_file(%{file_id: "file123"}, "token")

    assert error.details.message == message
  end

  # The recorded error body cut off after half its bytes, as a dropped
  # connection leaves it: the content type still says JSON, the body no
  # longer decodes.
  test "a failed download with a truncated JSON error body keeps the raw body" do
    recorded = recorded_download!("file_download_not_found")
    encoded = Jason.encode!(recorded["body"])
    truncated = binary_part(encoded, 0, div(byte_size(encoded), 2))

    assert {:error, %Jason.DecodeError{}} = Jason.decode(truncated)

    Req.Test.stub(__MODULE__, fn conn ->
      replay_download(conn, recorded, truncated)
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
             Client.download_file(%{file_id: "file123"}, "token")

    assert error.details.body_summary == %{type: :binary, bytes: byte_size(truncated)}
  end

  # The recorded 404 with its content type replaced by text/plain or removed.
  # The body is still Google's valid JSON error, so only the missing JSON
  # media type keeps it raw.
  for {label, content_type} <- [
        {"a text/plain content type", "text/plain; charset=UTF-8"},
        {"no content type", nil}
      ] do
    test "a failed download with #{label} keeps the raw body" do
      recorded =
        "file_download_not_found"
        |> recorded_download!()
        |> with_content_type(unquote(content_type))

      body = Jason.encode!(recorded["body"])

      Req.Test.stub(__MODULE__, fn conn ->
        replay_download(conn, recorded, body)
      end)

      assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
               Client.download_file(%{file_id: "file123"}, "token")

      assert error.details.body_summary == %{type: :binary, bytes: byte_size(body)}
    end
  end

  # The recorded 404 with its content type replaced by a structured JSON
  # media type, which ends in +json instead of being application/json.
  test "a failed download with a +json content type keeps Google's error message" do
    recorded =
      "file_download_not_found"
      |> recorded_download!()
      |> with_content_type("application/problem+json")

    %{"error" => %{"message" => message}} = recorded["body"]

    Req.Test.stub(__MODULE__, fn conn ->
      replay_download(conn, recorded, Jason.encode!(recorded["body"]))
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
             Client.download_file(%{file_id: "file123"}, "token")

    assert error.details.message == message
  end

  # The recorded 404s of a download and of an export with only their content
  # type changed, so the body stays Google's valid JSON error and the media
  # type alone decides whether the error keeps Google's message. Media types
  # ignore case. A type is JSON as application/json or with a +json suffix;
  # application/x-ndjson ends in json without one.
  content_type_cases = [
    {"an upper-case JSON content type", "APPLICATION/JSON; charset=UTF-8", :message},
    {"an upper-case +json content type", "Application/Problem+JSON", :message},
    {"an application/x-ndjson content type", "application/x-ndjson", :raw}
  ]

  # The cases the download tests above cover, for an export.
  export_cases = [
    {"its recorded JSON content type", "application/json; charset=UTF-8", :message},
    {"a +json content type", "application/problem+json", :message},
    {"a text/plain content type", "text/plain; charset=UTF-8", :raw},
    {"no content type", nil, :raw}
  ]

  for {operation, cases} <- [
        download: content_type_cases,
        export: export_cases ++ content_type_cases
      ],
      {label, content_type, outcome} <- cases do
    kept = if outcome == :message, do: "Google's error message", else: "the raw body"

    test "a failed #{operation} with #{label} keeps #{kept}" do
      recorded =
        unquote(operation)
        |> not_found_recording()
        |> with_content_type(unquote(content_type))

      body = Jason.encode!(recorded["body"])

      Req.Test.stub(__MODULE__, fn conn ->
        replay_download(conn, recorded, body)
      end)

      assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
               request_content(unquote(operation))

      case unquote(outcome) do
        :message ->
          assert error.details.message == recorded["body"]["error"]["message"]

        :raw ->
          assert error.details.body_summary == %{type: :binary, bytes: byte_size(body)}
      end
    end
  end

  # The recorded export error cut off after half its bytes.
  test "a failed export with a truncated JSON error body keeps the raw body" do
    recorded = not_found_recording(:export)
    encoded = Jason.encode!(recorded["body"])
    truncated = binary_part(encoded, 0, div(byte_size(encoded), 2))

    assert {:error, %Jason.DecodeError{}} = Jason.decode(truncated)

    Req.Test.stub(__MODULE__, fn conn ->
      replay_download(conn, recorded, truncated)
    end)

    assert {:error, %Jido.Connect.Error.ProviderError{provider: :google, status: 404} = error} =
             request_content(:export)

    assert error.details.body_summary == %{type: :binary, bytes: byte_size(truncated)}
  end

  defp not_found_recording(:download), do: recorded_download!("file_download_not_found")
  defp not_found_recording(:export), do: recorded_download!("file_export_not_found")

  defp request_content(:download), do: Client.download_file(%{file_id: "file123"}, "token")

  defp request_content(:export),
    do: Client.export_file(%{file_id: "file123", mime_type: "text/plain"}, "token")

  # The replay needs the recorded status and headers, and the change test the
  # recorded request path, which `LiveSmoke.fixture!/2` leaves out, so this
  # loads the whole recording.
  defp recorded_download!(name) do
    ConnectorContracts.google_fixture!(
      :google_drive,
      "recorded/#{name}.json",
      __DIR__
    )
  end

  # Answers with the recorded status and headers around `body`, leaving out
  # the length and checksum headers of the recorded bytes.
  defp replay_download(conn, recorded, body) do
    headers =
      for {name, values} <- Map.drop(recorded["headers"], ["content-length", "x-goog-hash"]),
          do: {name, Enum.join(values, ", ")}

    conn
    |> Plug.Conn.merge_resp_headers(headers)
    |> Plug.Conn.resp(recorded["status"], body)
  end

  # Replaces the recorded content type; nil removes the header.
  defp with_content_type(recorded, nil),
    do: update_in(recorded["headers"], &Map.delete(&1, "content-type"))

  defp with_content_type(recorded, content_type),
    do: put_in(recorded["headers"]["content-type"], [content_type])

  test "deletes files" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/files/file123"
      assert conn.query_params["supportsAllDrives"] == "true"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok, %{file_id: "file123", deleted?: true}} =
             Client.delete_file(%{file_id: "file123", supports_all_drives: true}, "token")
  end

  test "lists file permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/permissions"
      assert conn.query_params["pageSize"] == "50"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["useDomainAdminAccess"] == "false"
      assert conn.query_params["fields"] == Fields.permission_list()

      Req.Test.json(conn, %{
        "permissions" => [
          %{
            "id" => "perm123",
            "type" => "user",
            "role" => "reader",
            "emailAddress" => "reader@example.com"
          }
        ],
        "nextPageToken" => "next-perm"
      })
    end)

    assert {:ok, %{permissions: [%Permission{} = permission], next_page_token: "next-perm"}} =
             Client.list_permissions(
               %{
                 file_id: "file123",
                 page_size: 50,
                 supports_all_drives: true,
                 use_domain_admin_access: false
               },
               "token"
             )

    assert permission.permission_id == "perm123"
    assert permission.email_address == "reader@example.com"
  end

  test "creates file permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files/file123/permissions"
      assert conn.query_params["sendNotificationEmail"] == "false"
      assert conn.query_params["transferOwnership"] == "false"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "type" => "user",
               "role" => "reader",
               "emailAddress" => "reader@example.com"
             }

      Req.Test.json(conn, %{
        "id" => "perm456",
        "type" => "user",
        "role" => "reader",
        "emailAddress" => "reader@example.com"
      })
    end)

    assert {:ok, %Permission{} = permission} =
             Client.create_permission(
               %{
                 file_id: "file123",
                 type: "user",
                 role: "reader",
                 email_address: "reader@example.com",
                 send_notification_email: false,
                 transfer_ownership: false
               },
               "token"
             )

    assert permission.permission_id == "perm456"
    assert permission.role == "reader"
  end

  test "gets file permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/permissions/perm123"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["useDomainAdminAccess"] == "true"
      assert conn.query_params["fields"] == Fields.permission_metadata()

      Req.Test.json(conn, %{
        "id" => "perm123",
        "type" => "user",
        "role" => "reader",
        "emailAddress" => "reader@example.com"
      })
    end)

    assert {:ok, %Permission{} = permission} =
             Client.get_permission(
               %{
                 file_id: "file123",
                 permission_id: "perm123",
                 supports_all_drives: true,
                 use_domain_admin_access: true
               },
               "token"
             )

    assert permission.permission_id == "perm123"
    assert permission.role == "reader"
  end

  test "updates file permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/files/file123/permissions/perm123"
      assert conn.query_params["removeExpiration"] == "true"
      assert conn.query_params["transferOwnership"] == "false"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "role" => "writer",
               "allowFileDiscovery" => false
             }

      Req.Test.json(conn, %{
        "id" => "perm123",
        "type" => "user",
        "role" => "writer",
        "emailAddress" => "reader@example.com"
      })
    end)

    assert {:ok, %Permission{} = permission} =
             Client.update_permission(
               %{
                 file_id: "file123",
                 permission_id: "perm123",
                 role: "writer",
                 allow_file_discovery: false,
                 remove_expiration: true,
                 transfer_ownership: false
               },
               "token"
             )

    assert permission.permission_id == "perm123"
    assert permission.role == "writer"
  end

  test "deletes file permissions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/files/file123/permissions/perm123"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["useDomainAdminAccess"] == "false"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok, %{file_id: "file123", permission_id: "perm123", deleted?: true}} =
             Client.delete_permission(
               %{
                 file_id: "file123",
                 permission_id: "perm123",
                 supports_all_drives: true,
                 use_domain_admin_access: false
               },
               "token"
             )
  end

  test "lists file revisions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/revisions"
      assert conn.query_params["pageSize"] == "25"
      assert conn.query_params["pageToken"] == "page-1"
      assert conn.query_params["fields"] == Fields.revision_list()

      Req.Test.json(conn, %{
        "revisions" => [
          %{
            "id" => "rev1",
            "mimeType" => "application/pdf",
            "keepForever" => true,
            "modifiedTime" => "2026-05-05T12:00:00Z"
          }
        ],
        "nextPageToken" => "next-rev"
      })
    end)

    assert {:ok, %{revisions: [%Revision{} = revision], next_page_token: "next-rev"}} =
             Client.list_revisions(
               %{file_id: "file123", page_size: 25, page_token: "page-1"},
               "token"
             )

    assert revision.revision_id == "rev1"
    assert revision.keep_forever?
  end

  test "gets file revisions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/revisions/rev1"
      assert conn.query_params["acknowledgeAbuse"] == "false"
      assert conn.query_params["fields"] == Fields.revision_metadata()

      Req.Test.json(conn, %{
        "id" => "rev1",
        "mimeType" => "application/pdf",
        "published" => false,
        "keepForever" => true,
        "size" => "4096"
      })
    end)

    assert {:ok, %Revision{} = revision} =
             Client.get_revision(
               %{file_id: "file123", revision_id: "rev1", acknowledge_abuse: false},
               "token"
             )

    assert revision.revision_id == "rev1"
    assert revision.size == 4096
  end

  test "updates file revisions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/files/file123/revisions/rev1"
      assert conn.query_params["fields"] == Fields.revision_metadata()

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "keepForever" => true,
               "published" => false
             }

      Req.Test.json(conn, %{
        "id" => "rev1",
        "mimeType" => "application/pdf",
        "published" => false,
        "keepForever" => true
      })
    end)

    assert {:ok, %Revision{} = revision} =
             Client.update_revision(
               %{file_id: "file123", revision_id: "rev1", keep_forever: true, published: false},
               "token"
             )

    assert revision.revision_id == "rev1"
    assert revision.keep_forever?
    refute revision.published?
  end

  test "deletes file revisions" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/files/file123/revisions/rev1"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok, %{file_id: "file123", revision_id: "rev1", deleted?: true}} =
             Client.delete_revision(%{file_id: "file123", revision_id: "rev1"}, "token")
  end

  test "lists file comments" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/comments"
      assert conn.query_params["includeDeleted"] == "false"
      assert conn.query_params["pageSize"] == "25"
      assert conn.query_params["fields"] == Fields.comment_list()

      Req.Test.json(conn, %{
        "comments" => [
          %{"id" => "comment123", "content" => "Looks good", "resolved" => false}
        ],
        "nextPageToken" => "next-comment"
      })
    end)

    assert {:ok, %{comments: [%Comment{} = comment], next_page_token: "next-comment"}} =
             Client.list_comments(
               %{file_id: "file123", include_deleted: false, page_size: 25},
               "token"
             )

    assert comment.comment_id == "comment123"
    assert comment.content == "Looks good"
  end

  test "gets file comments" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/comments/comment123"
      assert conn.query_params["includeDeleted"] == "false"
      assert conn.query_params["fields"] == Fields.comment_metadata()

      Req.Test.json(conn, %{"id" => "comment123", "content" => "Looks good"})
    end)

    assert {:ok, %Comment{} = comment} =
             Client.get_comment(
               %{file_id: "file123", comment_id: "comment123", include_deleted: false},
               "token"
             )

    assert comment.comment_id == "comment123"
  end

  test "creates file comments" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files/file123/comments"
      assert conn.query_params["fields"] == Fields.comment_metadata()

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "content" => "Looks good",
               "anchor" => "{\"r\":\"head\"}"
             }

      Req.Test.json(conn, %{"id" => "comment456", "content" => "Looks good"})
    end)

    assert {:ok, %Comment{} = comment} =
             Client.create_comment(
               %{file_id: "file123", content: "Looks good", anchor: "{\"r\":\"head\"}"},
               "token"
             )

    assert comment.comment_id == "comment456"
  end

  test "updates file comments" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/files/file123/comments/comment123"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"content" => "Updated"}

      Req.Test.json(conn, %{"id" => "comment123", "content" => "Updated"})
    end)

    assert {:ok, %Comment{} = comment} =
             Client.update_comment(
               %{file_id: "file123", comment_id: "comment123", content: "Updated"},
               "token"
             )

    assert comment.content == "Updated"
  end

  test "deletes file comments" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/files/file123/comments/comment123"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok, %{file_id: "file123", comment_id: "comment123", deleted?: true}} =
             Client.delete_comment(%{file_id: "file123", comment_id: "comment123"}, "token")
  end

  test "lists comment replies" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/comments/comment123/replies"
      assert conn.query_params["includeDeleted"] == "false"
      assert conn.query_params["pageSize"] == "25"
      assert conn.query_params["fields"] == Fields.reply_list()

      Req.Test.json(conn, %{
        "replies" => [
          %{"id" => "reply123", "content" => "Agreed"}
        ],
        "nextPageToken" => "next-reply"
      })
    end)

    assert {:ok, %{replies: [%Reply{} = reply], next_page_token: "next-reply"}} =
             Client.list_replies(
               %{
                 file_id: "file123",
                 comment_id: "comment123",
                 include_deleted: false,
                 page_size: 25
               },
               "token"
             )

    assert reply.reply_id == "reply123"
  end

  test "gets comment replies" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/files/file123/comments/comment123/replies/reply123"
      assert conn.query_params["includeDeleted"] == "false"
      assert conn.query_params["fields"] == Fields.reply_metadata()

      Req.Test.json(conn, %{"id" => "reply123", "content" => "Agreed"})
    end)

    assert {:ok, %Reply{} = reply} =
             Client.get_reply(
               %{
                 file_id: "file123",
                 comment_id: "comment123",
                 reply_id: "reply123",
                 include_deleted: false
               },
               "token"
             )

    assert reply.reply_id == "reply123"
  end

  test "creates comment replies" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files/file123/comments/comment123/replies"
      assert conn.query_params["fields"] == Fields.reply_metadata()

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"content" => "Agreed"}

      Req.Test.json(conn, %{"id" => "reply456", "content" => "Agreed"})
    end)

    assert {:ok, %Reply{} = reply} =
             Client.create_reply(
               %{file_id: "file123", comment_id: "comment123", content: "Agreed"},
               "token"
             )

    assert reply.reply_id == "reply456"
  end

  test "updates comment replies" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/files/file123/comments/comment123/replies/reply123"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"content" => "Updated"}

      Req.Test.json(conn, %{"id" => "reply123", "content" => "Updated"})
    end)

    assert {:ok, %Reply{} = reply} =
             Client.update_reply(
               %{
                 file_id: "file123",
                 comment_id: "comment123",
                 reply_id: "reply123",
                 content: "Updated"
               },
               "token"
             )

    assert reply.content == "Updated"
  end

  test "deletes comment replies" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/files/file123/comments/comment123/replies/reply123"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok,
            %{file_id: "file123", comment_id: "comment123", reply_id: "reply123", deleted?: true}} =
             Client.delete_reply(
               %{file_id: "file123", comment_id: "comment123", reply_id: "reply123"},
               "token"
             )
  end

  test "lists shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/drives"
      assert conn.query_params["pageSize"] == "25"
      assert conn.query_params["q"] == "name contains 'Team'"
      assert conn.query_params["useDomainAdminAccess"] == "false"
      assert conn.query_params["fields"] == Fields.shared_drive_list()

      Req.Test.json(conn, %{
        "drives" => [%{"id" => "drive123", "name" => "Team Drive"}],
        "nextPageToken" => "next-drive"
      })
    end)

    assert {:ok, %{shared_drives: [%SharedDrive{} = shared_drive], next_page_token: "next-drive"}} =
             Client.list_shared_drives(
               %{page_size: 25, query: "name contains 'Team'", use_domain_admin_access: false},
               "token"
             )

    assert shared_drive.shared_drive_id == "drive123"
  end

  test "gets shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/drives/drive123"
      assert conn.query_params["useDomainAdminAccess"] == "false"
      assert conn.query_params["fields"] == Fields.shared_drive_metadata()

      Req.Test.json(conn, %{"id" => "drive123", "name" => "Team Drive"})
    end)

    assert {:ok, %SharedDrive{} = shared_drive} =
             Client.get_shared_drive(
               %{shared_drive_id: "drive123", use_domain_admin_access: false},
               "token"
             )

    assert shared_drive.name == "Team Drive"
  end

  test "creates shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/drives"
      assert conn.query_params["requestId"] == "request-123"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"name" => "Team Drive"}

      Req.Test.json(conn, %{"id" => "drive123", "name" => "Team Drive"})
    end)

    assert {:ok, %SharedDrive{} = shared_drive} =
             Client.create_shared_drive(
               %{request_id: "request-123", name: "Team Drive"},
               "token"
             )

    assert shared_drive.shared_drive_id == "drive123"
  end

  test "updates shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "PATCH"
      assert conn.request_path == "/v3/drives/drive123"
      assert conn.query_params["useDomainAdminAccess"] == "false"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{"name" => "Team Drive Renamed"}

      Req.Test.json(conn, %{"id" => "drive123", "name" => "Team Drive Renamed"})
    end)

    assert {:ok, %SharedDrive{} = shared_drive} =
             Client.update_shared_drive(
               %{
                 shared_drive_id: "drive123",
                 name: "Team Drive Renamed",
                 use_domain_admin_access: false
               },
               "token"
             )

    assert shared_drive.name == "Team Drive Renamed"
  end

  test "deletes shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "DELETE"
      assert conn.request_path == "/v3/drives/drive123"
      assert conn.query_params["useDomainAdminAccess"] == "false"
      assert conn.query_params["allowItemDeletion"] == "false"

      Plug.Conn.resp(conn, 204, "")
    end)

    assert {:ok, %{shared_drive_id: "drive123", deleted?: true}} =
             Client.delete_shared_drive(
               %{
                 shared_drive_id: "drive123",
                 use_domain_admin_access: false,
                 allow_item_deletion: false
               },
               "token"
             )
  end

  test "hides and unhides shared drives" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path in ["/v3/drives/drive123/hide", "/v3/drives/drive123/unhide"]
      assert conn.query_params["fields"] == Fields.shared_drive_metadata()

      hidden? = conn.request_path == "/v3/drives/drive123/hide"
      Req.Test.json(conn, %{"id" => "drive123", "name" => "Team Drive", "hidden" => hidden?})
    end)

    assert {:ok, %SharedDrive{hidden?: true}} =
             Client.hide_shared_drive(%{shared_drive_id: "drive123"}, "token")

    assert {:ok, %SharedDrive{hidden?: false}} =
             Client.unhide_shared_drive(%{shared_drive_id: "drive123"}, "token")
  end

  test "gets a change start page token" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/changes/startPageToken"
      assert conn.query_params["supportsAllDrives"] == "true"

      Req.Test.json(conn, %{"startPageToken" => "start-token"})
    end)

    assert {:ok, %{start_page_token: "start-token"}} =
             Client.get_start_page_token(%{supports_all_drives: true}, "token")
  end

  test "lists file changes" do
    # The live change log after an edit of a Google Doc, under the client's
    # default change fields, with each file's full metadata. Drive may log
    # other changes on the same page; the live test finds the edited document
    # among them and exports it next, so the export's recorded path names it.
    %{"request" => %{"path" => export_path}} = recorded_download!("file_export_edited")
    ["", "drive", "v3", "files", file_id, "export"] = String.split(export_path, "/")

    %{"changes" => recorded_changes, "newStartPageToken" => new_start_page_token} =
      page = LiveSmoke.fixture!(:google_drive, "file_changed_edited")

    %{"file" => recorded_file} = Enum.find(recorded_changes, &(&1["fileId"] == file_id))

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "GET"
      assert conn.request_path == "/v3/changes"
      assert conn.query_params["pageToken"] == "start-token"
      assert conn.query_params["pageSize"] == "50"
      assert conn.query_params["includeRemoved"] == "true"
      assert conn.query_params["fields"] =~ "newStartPageToken,changes"
      refute conn.query_params["fields"] =~ "changeId"

      Req.Test.json(conn, page)
    end)

    assert {:ok, %{changes: changes, new_start_page_token: ^new_start_page_token}} =
             Client.list_changes(
               %{
                 page_token: "start-token",
                 page_size: 50,
                 include_removed: true
               },
               "token"
             )

    assert length(changes) == length(recorded_changes)
    assert %Change{} = change = Enum.find(changes, &(&1.file_id == file_id))
    assert change.file.file_id == file_id
    assert change.file.mime_type == recorded_file["mimeType"]
    assert change.file.modified_time == recorded_file["modifiedTime"]
  end

  test "starts a changes watch channel" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/changes/watch"
      assert conn.query_params["pageToken"] == "start-token"
      assert conn.query_params["pageSize"] == "100"
      assert conn.query_params["spaces"] == "drive"
      assert conn.query_params["includeRemoved"] == "true"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "id" => "channel-123",
               "type" => "web_hook",
               "address" => "https://example.com/drive/webhook",
               "token" => "route=drive",
               "expiration" => 1_770_000_000_000
             }

      Req.Test.json(conn, %{
        "kind" => "api#channel",
        "id" => "channel-123",
        "resourceId" => "resource-123",
        "resourceUri" => "https://www.googleapis.com/drive/v3/changes",
        "token" => "route=drive",
        "expiration" => 1_770_000_000_000
      })
    end)

    assert {:ok, %Channel{} = channel} =
             Client.watch_changes(
               %{
                 page_token: "start-token",
                 page_size: 100,
                 spaces: "drive",
                 include_removed: true,
                 channel_id: "channel-123",
                 channel_type: "webhook",
                 address: "https://example.com/drive/webhook",
                 token: "route=drive",
                 expiration_ms: 1_770_000_000_000
               },
               "token"
             )

    assert channel.channel_id == "channel-123"
    assert channel.resource_id == "resource-123"
    assert channel.expiration == "1770000000000"
  end

  test "starts a file watch channel" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/files/file123/watch"
      assert conn.query_params["supportsAllDrives"] == "true"
      assert conn.query_params["includePermissionsForView"] == "published"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "id" => "file-channel-123",
               "type" => "web_hook",
               "address" => "https://example.com/drive/file-webhook"
             }

      Req.Test.json(conn, %{
        "kind" => "api#channel",
        "id" => "file-channel-123",
        "resourceId" => "file-resource-123",
        "resourceUri" => "https://www.googleapis.com/drive/v3/files/file123"
      })
    end)

    assert {:ok, %Channel{} = channel} =
             Client.watch_file(
               %{
                 file_id: "file123",
                 channel_id: "file-channel-123",
                 address: "https://example.com/drive/file-webhook",
                 supports_all_drives: true,
                 include_permissions_for_view: "published"
               },
               "token"
             )

    assert channel.channel_id == "file-channel-123"
    assert channel.resource_uri == "https://www.googleapis.com/drive/v3/files/file123"
  end

  test "stops a watch channel" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      assert conn.request_path == "/v3/channels/stop"

      {:ok, body, conn} = Plug.Conn.read_body(conn)

      assert Jason.decode!(body) == %{
               "id" => "channel-123",
               "resourceId" => "resource-123"
             }

      Req.Test.json(conn, %{})
    end)

    assert {:ok, %{channel_id: "channel-123", resource_id: "resource-123", stopped?: true}} =
             Client.stop_channel(
               %{channel_id: "channel-123", resource_id: "resource-123"},
               "token"
             )
  end
end
