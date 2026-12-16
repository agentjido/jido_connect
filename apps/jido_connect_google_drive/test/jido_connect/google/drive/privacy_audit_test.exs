defmodule Jido.Connect.Google.Drive.PrivacyAuditTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Drive
  alias Jido.Connect.Google.Drive.Normalizer
  alias Jido.Connect.Google.TestSupport.ConnectorContracts

  test "classifies every Drive action and trigger privacy boundary" do
    ConnectorContracts.assert_privacy_matrix(
      Drive,
      [
        action("google.drive.about.get", :workspace_metadata, :read, :none,
          text_includes: ["quota", "metadata"]
        ),
        action("google.drive.files.list", :workspace_metadata, :read, :none),
        action("google.drive.file.get", :workspace_metadata, :read, :none,
          text_includes: ["metadata"]
        ),
        action("google.drive.storage.items.list", :personal_data, :read, :none,
          text_includes: ["permissions"]
        ),
        action("google.drive.storage.item.get", :personal_data, :read, :none,
          text_includes: ["permissions"]
        ),
        action("google.drive.storage.item.move", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["parents", "folder"]
        ),
        action("google.drive.file.create", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["metadata"]
        ),
        action("google.drive.folder.create", :workspace_metadata, :write, :required_for_ai),
        action("google.drive.file.upload", :workspace_content, :external_write, :required_for_ai,
          text_includes: ["Upload", "content"]
        ),
        action("google.drive.file.copy", :workspace_metadata, :write, :required_for_ai),
        action("google.drive.file.update", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["metadata"]
        ),
        action("google.drive.file.export", :workspace_content, :read, :none,
          text_includes: ["file content"]
        ),
        action("google.drive.file.download", :workspace_content, :read, :none,
          text_includes: ["file content"]
        ),
        action("google.drive.file.delete", :workspace_metadata, :destructive, :always),
        action("google.drive.permissions.list", :personal_data, :read, :none,
          text_includes: ["permissions"]
        ),
        action("google.drive.permission.create", :personal_data, :external_write, :always,
          text_includes: ["permission"]
        ),
        action("google.drive.permission.get", :personal_data, :read, :none,
          text_includes: ["permission"]
        ),
        action("google.drive.permission.update", :personal_data, :external_write, :always,
          text_includes: ["permission"]
        ),
        action("google.drive.permission.delete", :personal_data, :destructive, :always,
          text_includes: ["permission", "revoke"]
        ),
        action("google.drive.revisions.list", :workspace_metadata, :read, :none,
          text_includes: ["revision"]
        ),
        action("google.drive.revision.get", :workspace_metadata, :read, :none,
          text_includes: ["revision"]
        ),
        action("google.drive.revision.update", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["revision"]
        ),
        action("google.drive.revision.delete", :workspace_metadata, :destructive, :always,
          text_includes: ["revision", "Permanently"]
        ),
        action("google.drive.comments.list", :workspace_content, :read, :none,
          text_includes: ["comments"]
        ),
        action("google.drive.comment.get", :workspace_content, :read, :none,
          text_includes: ["comment"]
        ),
        action("google.drive.comment.create", :workspace_content, :external_write, :always,
          text_includes: ["comment"]
        ),
        action("google.drive.comment.update", :workspace_content, :write, :required_for_ai,
          text_includes: ["comment"]
        ),
        action("google.drive.comment.delete", :workspace_content, :destructive, :always,
          text_includes: ["comment"]
        ),
        action("google.drive.replies.list", :workspace_content, :read, :none,
          text_includes: ["replies"]
        ),
        action("google.drive.reply.get", :workspace_content, :read, :none,
          text_includes: ["reply"]
        ),
        action("google.drive.reply.create", :workspace_content, :external_write, :always,
          text_includes: ["reply"]
        ),
        action("google.drive.reply.update", :workspace_content, :write, :required_for_ai,
          text_includes: ["reply"]
        ),
        action("google.drive.reply.delete", :workspace_content, :destructive, :always,
          text_includes: ["reply"]
        ),
        action("google.drive.shared_drives.list", :workspace_metadata, :read, :none,
          text_includes: ["shared drives"]
        ),
        action("google.drive.shared_drive.get", :workspace_metadata, :read, :none,
          text_includes: ["shared-drive"]
        ),
        action("google.drive.shared_drive.create", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["shared drive"]
        ),
        action("google.drive.shared_drive.update", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["shared-drive"]
        ),
        action("google.drive.shared_drive.delete", :workspace_metadata, :destructive, :always,
          text_includes: ["shared drive"]
        ),
        action("google.drive.shared_drive.hide", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["shared drive"]
        ),
        action("google.drive.shared_drive.unhide", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["shared drive"]
        ),
        action("google.drive.changes.get_start_page_token", :workspace_metadata, :read, :none,
          text_includes: ["cursor"]
        ),
        action("google.drive.changes.list", :workspace_metadata, :read, :none,
          text_includes: ["changes"]
        ),
        action("google.drive.collection.watch", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["collection", "cursor"]
        ),
        action("google.drive.collection.changes.list", :workspace_metadata, :read, :none,
          text_includes: ["collection", "signals"]
        ),
        action("google.drive.changes.watch", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["push", "notification"]
        ),
        action("google.drive.file.watch", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["push", "notification"]
        ),
        action("google.drive.channel.stop", :workspace_metadata, :write, :required_for_ai,
          text_includes: ["push", "notification"]
        )
      ],
      [
        trigger("google.drive.file.changed", :workspace_metadata,
          text_includes: ["file", "changed"]
        ),
        trigger("google.drive.file.changed.push", :workspace_metadata,
          text_includes: ["push", "notification"]
        ),
        trigger("google.drive.collection.changes", :workspace_metadata,
          text_includes: ["collection", "deltas"]
        ),
        trigger("google.drive.collection.changes.push", :workspace_metadata,
          text_includes: ["collection", "push"]
        )
      ]
    )
  end

  test "normalizes Drive file metadata without content bytes" do
    {:ok, file} =
      Normalizer.file(%{
        "id" => "file123",
        "name" => "Budget.pdf",
        "mimeType" => "application/pdf",
        "content" => "raw-bytes",
        "contentBytes" => "raw-bytes",
        "webContentLink" => "https://drive.example/download"
      })

    file = Map.from_struct(file)

    refute Map.has_key?(file, :content)
    refute Map.has_key?(file, :content_bytes)
    refute inspect(file) =~ "raw-bytes"
    assert file.web_content_link == "https://drive.example/download"
  end

  defp action(id, classification, risk, confirmation, opts \\ []) do
    %{
      id: id,
      classification: classification,
      risk: risk,
      confirmation: confirmation,
      text_includes: Keyword.get(opts, :text_includes, [])
    }
  end

  defp trigger(id, classification, opts) do
    %{
      id: id,
      classification: classification,
      text_includes: Keyword.get(opts, :text_includes, [])
    }
  end
end
