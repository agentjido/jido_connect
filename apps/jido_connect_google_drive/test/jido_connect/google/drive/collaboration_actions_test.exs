defmodule Jido.Connect.Google.Drive.CollaborationActionsTest do
  # Permissions, revisions, comments, replies and shared drives.
  use ExUnit.Case, async: true

  import Jido.Connect.Google.Drive.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Google.Drive

  test "invokes list permissions through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              permissions: [
                %{
                  permission_id: "perm123",
                  type: "user",
                  role: "reader",
                  email_address: "reader@example.com"
                }
              ],
              next_page_token: "next-perm"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permissions.list",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes create permission through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              permission: %{
                permission_id: "perm456",
                type: "user",
                role: "reader",
                email_address: "reader@example.com"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.create",
               %{
                 file_id: "file123",
                 type: "user",
                 role: "reader",
                 email_address: " reader@example.com "
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes get permission through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              permission: %{
                permission_id: "perm123",
                type: "user",
                role: "reader",
                email_address: "reader@example.com"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.get",
               %{file_id: "file123", permission_id: "perm123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes update permission through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              permission: %{
                permission_id: "perm123",
                role: "writer",
                email_address: "reader@example.com"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.update",
               %{file_id: "file123", permission_id: "perm123", role: "writer"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes delete permission through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{result: %{file_id: "file123", permission_id: "perm123", deleted?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.delete",
               %{file_id: "file123", permission_id: "perm123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes revision actions through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              revisions: [
                %{
                  revision_id: "rev1",
                  mime_type: "application/pdf",
                  keep_forever?: false
                }
              ],
              next_page_token: "next-rev"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.revisions.list",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              revision: %{
                revision_id: "rev1",
                mime_type: "application/pdf",
                keep_forever?: false
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.revision.get",
               %{file_id: "file123", revision_id: "rev1"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes revision mutations through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok,
            %{
              revision: %{
                revision_id: "rev1",
                mime_type: "application/pdf",
                keep_forever?: true
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.revision.update",
               %{file_id: "file123", revision_id: "rev1", keep_forever: true},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{result: %{file_id: "file123", revision_id: "rev1", deleted?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.revision.delete",
               %{file_id: "file123", revision_id: "rev1"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes comment read actions through injected client and lease" do
    {context, lease} = context_and_lease(scopes: read_content_scopes())

    assert {:ok,
            %{
              comments: [%{comment_id: "comment123", content: "Looks good"}],
              next_page_token: "next-comment"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comments.list",
               %{file_id: "file123"},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{comment: %{comment_id: "comment123", content: "Looks good"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.get",
               %{file_id: "file123", comment_id: "comment123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes comment mutations through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{comment: %{comment_id: "comment456", content: "Looks good"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.create",
               %{file_id: "file123", content: " Looks good "},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{comment: %{comment_id: "comment123", content: "Updated"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.update",
               %{file_id: "file123", comment_id: "comment123", content: " Updated "},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{result: %{file_id: "file123", comment_id: "comment123", deleted?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.delete",
               %{file_id: "file123", comment_id: "comment123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes reply read actions through injected client and lease" do
    {context, lease} = context_and_lease(scopes: read_content_scopes())

    assert {:ok,
            %{
              replies: [%{reply_id: "reply123", content: "Agreed"}],
              next_page_token: "next-reply"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.replies.list",
               %{file_id: "file123", comment_id: "comment123"},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{reply: %{reply_id: "reply123", content: "Agreed"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.get",
               %{file_id: "file123", comment_id: "comment123", reply_id: "reply123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes reply mutations through injected client and lease" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:ok, %{reply: %{reply_id: "reply456", content: "Agreed"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.create",
               %{file_id: "file123", comment_id: "comment123", content: " Agreed "},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{reply: %{reply_id: "reply123", content: "Updated"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.update",
               %{
                 file_id: "file123",
                 comment_id: "comment123",
                 reply_id: "reply123",
                 content: " Updated "
               },
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              result: %{
                file_id: "file123",
                comment_id: "comment123",
                reply_id: "reply123",
                deleted?: true
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.delete",
               %{file_id: "file123", comment_id: "comment123", reply_id: "reply123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes shared-drive read actions through injected client and lease" do
    {context, lease} = context_and_lease(scopes: read_content_scopes())

    assert {:ok,
            %{
              shared_drives: [%{shared_drive_id: "drive123", name: "Team Drive"}],
              next_page_token: "next-drive"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drives.list",
               %{},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{shared_drive: %{shared_drive_id: "drive123", name: "Team Drive"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.get",
               %{shared_drive_id: "drive123"},
               context: context,
               credential_lease: lease
             )
  end

  test "invokes shared-drive admin mutations through injected client and lease" do
    {context, lease} = context_and_lease(scopes: full_drive_scopes())

    assert {:ok, %{shared_drive: %{shared_drive_id: "drive123", name: "Team Drive"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.create",
               %{request_id: " request-123 ", name: " Team Drive "},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{shared_drive: %{shared_drive_id: "drive123", name: "Team Drive Renamed"}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.update",
               %{shared_drive_id: "drive123", name: " Team Drive Renamed "},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{shared_drive: %{shared_drive_id: "drive123", hidden?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.hide",
               %{shared_drive_id: "drive123"},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{shared_drive: %{shared_drive_id: "drive123", hidden?: false}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.unhide",
               %{shared_drive_id: "drive123"},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{result: %{shared_drive_id: "drive123", deleted?: true}}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.delete",
               %{shared_drive_id: "drive123"},
               context: context,
               credential_lease: lease
             )
  end
end
