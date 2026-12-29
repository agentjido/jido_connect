defmodule Jido.Connect.Google.Drive.InputValidationTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Google.Drive.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Google.Drive

  test "create permission validates role and target input" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_permission,
              details: %{field: :email_address}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.create",
               %{file_id: "file123", type: "user", role: "reader"},
               context: context,
               credential_lease: lease
             )
  end

  test "create permission rejects whitespace-only targets" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_permission,
              details: %{field: :email_address}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.create",
               %{file_id: "file123", type: "user", role: "reader", email_address: "  "},
               context: context,
               credential_lease: lease
             )
  end

  test "permission update validates mutation inputs" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_permission,
              details: %{field: :permission_update}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.update",
               %{file_id: "file123", permission_id: "perm123"},
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_permission,
              details: %{field: :transfer_ownership}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.permission.update",
               %{file_id: "file123", permission_id: "perm123", role: "owner"},
               context: context,
               credential_lease: lease
             )
  end

  test "revision update validates mutation inputs" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_revision,
              details: %{field: :revision_update}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.revision.update",
               %{file_id: "file123", revision_id: "rev1"},
               context: context,
               credential_lease: lease
             )
  end

  test "comment mutations validate content inputs" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_comment,
              details: %{field: :content}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.create",
               %{file_id: "file123", content: "  "},
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_comment,
              details: %{field: :content}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.comment.update",
               %{file_id: "file123", comment_id: "comment123", content: "  "},
               context: context,
               credential_lease: lease
             )
  end

  test "reply mutations validate payload inputs" do
    {context, lease} = context_and_lease(scopes: write_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_reply,
              details: %{field: :reply_create}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.create",
               %{file_id: "file123", comment_id: "comment123"},
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_reply,
              details: %{field: :content}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.reply.update",
               %{
                 file_id: "file123",
                 comment_id: "comment123",
                 reply_id: "reply123",
                 content: "  "
               },
               context: context,
               credential_lease: lease
             )
  end

  test "shared-drive mutations validate admin inputs" do
    {context, lease} = context_and_lease(scopes: full_drive_scopes())

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_shared_drive,
              details: %{field: :name}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.create",
               %{request_id: "request-123", name: "  "},
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_shared_drive,
              details: %{field: :shared_drive_update}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.update",
               %{shared_drive_id: "drive123"},
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_shared_drive,
              details: %{field: :allow_item_deletion}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.shared_drive.delete",
               %{shared_drive_id: "drive123", allow_item_deletion: true},
               context: context,
               credential_lease: lease
             )
  end
end
