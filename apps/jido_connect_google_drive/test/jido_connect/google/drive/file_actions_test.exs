defmodule Jido.Connect.Google.Drive.FileActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Google.Drive.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Google.Drive
  alias Jido.Connect.Google.Drive.TestSupport.FakeDriveClient

  @starred_file_id "1JphxvbpUOuOhN326OEz9UnJqtAy99n4l"
  @unstarred_file_id "1cihn1Qw5ruqogYtAdjOkPWeA3f2KhwK-"
  @selection_folder_id "18wQ5cSzJVV4Hpxmx_okyZi1-Oo1T10wy"

  test "invokes list files through injected client and lease" do
    {context, lease} = context_and_lease()
    input = %{query: FakeDriveClient.selection_query(), page_size: 1}

    assert {:ok, %{files: [unstarred], next_page_token: page_token}} =
             Connect.invoke(Drive.integration(), "google.drive.files.list", input,
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{files: [starred]} = final} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.files.list",
               Map.put(input, :page_token, page_token),
               context: context,
               credential_lease: lease
             )

    refute Map.has_key?(final, :next_page_token)

    assert %{
             file_id: @unstarred_file_id,
             name: "jcl-live unstarred.txt",
             mime_type: "text/plain",
             parents: [@selection_folder_id],
             starred?: false,
             modified_time: "2026-10-30T15:29:47.460Z"
           } = unstarred

    assert %{
             file_id: @starred_file_id,
             name: "jcl-live starred.txt",
             mime_type: "text/plain",
             parents: [@selection_folder_id],
             starred?: true,
             modified_time: "2026-10-30T15:29:45.332Z"
           } = starred
  end

  test "invokes Drive actions with service-account leases" do
    {context, lease} =
      context_and_lease(
        profile: :service_account,
        owner_type: :system,
        owner_id: "svc@example.iam.gserviceaccount.com",
        scopes: ["https://www.googleapis.com/auth/drive.metadata.readonly"]
      )

    assert {:ok, %{files: [%{file_id: "file123", name: "Budget.pdf"}]}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.files.list",
               %{query: "mimeType = 'application/pdf'"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes get file through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              file: %{
                file_id: @starred_file_id,
                name: "jcl-live starred.txt",
                starred?: true,
                modified_time: "2026-10-30T15:29:45.332Z"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.get",
               %{file_id: @starred_file_id},
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              file: %{
                file_id: @unstarred_file_id,
                name: "jcl-live unstarred.txt",
                starred?: false,
                modified_time: "2026-10-30T15:29:47.460Z"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.get",
               %{file_id: @unstarred_file_id},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes Drive about through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              about: %{
                user: %{"emailAddress" => "owner@example.com"},
                storage_quota: %{"limit" => "1000", "usage" => "25"}
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.about.get",
               %{},
               context: context,
               credential_lease: lease
             )
  end

  test "metadata read actions accept broader Drive readonly scope" do
    {context, lease} =
      context_and_lease(
        scopes: [
          "openid",
          "email",
          "profile",
          "https://www.googleapis.com/auth/drive.readonly"
        ]
      )

    assert {:ok, %{file: %{file_id: "file123"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.get",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )
  end

  test "fails before handler execution when required Drive scopes are missing" do
    {context, lease} = context_and_lease(scopes: ["openid", "email", "profile"])

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/drive.metadata.readonly"]
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.get",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes create file through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{file: %{file_id: "created123", name: "Notes", parents: ["folder123"]}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.create",
               %{name: "Notes", mime_type: "text/plain", parents: ["folder123"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes create folder through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{folder: %{folder_id: "folder456", name: "Reports", parents: ["root"]}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.folder.create",
               %{name: "Reports", parents: ["root"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes upload file through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{file: %{file_id: "uploaded123", name: "Notes", parents: ["folder123"]}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{
                 name: "Notes",
                 content: "hello",
                 mime_type: "text/plain",
                 parents: ["folder123"]
               },
               context: context,
               credential_lease: lease
             )
  end

  test "decodes base64 file content and applies the default MIME type" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{file: %{file_id: "image123", name: "Image"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{
                 name: "Image",
                 content_base64: Base.encode64(<<0, 255>>)
               },
               context: context,
               credential_lease: lease
             )
  end

  test "rejects missing, ambiguous, invalid, and oversized upload content" do
    {context, lease} = context_and_lease(scopes: write_scopes())
    opts = [context: context, credential_lease: lease]

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_upload_content,
              subject: :content
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{name: "Missing"},
               opts
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_upload_content,
              subject: :content
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{name: "Ambiguous", content: "hello", content_base64: "aGVsbG8="},
               opts
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_upload_content,
              subject: :content_base64
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{name: "Invalid", content_base64: "%%%"},
               opts
             )

    oversized_content = :binary.copy(<<0>>, 5 * 1024 * 1024 + 1)

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :upload_too_large,
              subject: :content
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{name: "Large", content: oversized_content},
               opts
             )

    oversized_base64 = :binary.copy("A", 4 * div(5 * 1024 * 1024 + 2, 3) + 4)

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :upload_too_large,
              subject: :content_base64
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{name: "Large base64", content_base64: oversized_base64},
               opts
             )
  end

  test "rejects invalid upload MIME types" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_mime_type,
              subject: :mime_type
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.upload",
               %{
                 name: "Invalid MIME type",
                 content: "hello",
                 mime_type: "text/plain\r\nx-injected: true"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes copy file through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{file: %{file_id: "copy123", name: "Budget Copy.pdf"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.copy",
               %{file_id: "file123", name: "Budget Copy.pdf", parents: ["folder123"]},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes update file through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{file: %{file_id: "file123", name: "Renamed.pdf"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.update",
               %{file_id: "file123", name: "Renamed.pdf"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes export file through injected client and lease" do
    {context, lease} =
      context_and_lease(
        scopes: [
          "openid",
          "email",
          "profile",
          "https://www.googleapis.com/auth/drive.readonly"
        ]
      )

    assert {:ok,
            %{
              file_content: %{
                file_id: "file123",
                mime_type: "text/csv",
                content: "name,total\nBudget,10\n",
                encoding: "utf-8",
                binary: false
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.export",
               %{file_id: "file123", mime_type: "text/csv"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes download file through injected client and lease" do
    {context, lease} =
      context_and_lease(
        scopes: [
          "openid",
          "email",
          "profile",
          "https://www.googleapis.com/auth/drive.readonly"
        ]
      )

    assert {:ok,
            %{
              file_content: %{
                file_id: "file123",
                mime_type: "application/pdf",
                content_base64: "AAEC",
                encoding: "base64",
                binary: true
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.download",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes delete file through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{result: %{file_id: "file123", deleted?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.delete",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )
  end

  test "content actions require file content scopes" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/drive.readonly"]
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.export",
               %{file_id: "file123", mime_type: "text/csv"},
               context: context,
               credential_lease: lease
             )
  end

  test "write actions require drive.file scope" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["https://www.googleapis.com/auth/drive.file"]
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.update",
               %{file_id: "file123", name: "Renamed.pdf"},
               context: context,
               credential_lease: lease
             )
  end
end
