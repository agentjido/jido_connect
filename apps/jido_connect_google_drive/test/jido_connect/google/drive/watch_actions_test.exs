defmodule Jido.Connect.Google.Drive.WatchActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Google.Drive.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Google.Drive

  test "invokes changes watch through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok, %{start_page_token: "start-token"}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.changes.get_start_page_token",
               %{},
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              changes: [
                %{
                  file_id: "file123",
                  file: %{file_id: "file123", name: "Budget.pdf"}
                }
              ],
              new_start_page_token: "next-token"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.changes.list",
               %{page_token: "start-token"},
               context: context,
               credential_lease: lease
             )

    assert {:ok, %{changes: [minimal_change]}} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.changes.list",
               %{page_token: "minimal-change"},
               context: context,
               credential_lease: lease
             )

    refute Map.has_key?(minimal_change, :owners)
    refute Map.has_key?(minimal_change, :permissions)
    refute Map.has_key?(minimal_change, :file)

    assert {:ok,
            %{
              signals: [
                %{
                  provider: "google_drive",
                  collection_match: "unknown",
                  provider_record_id: "file123",
                  change_type: "updated"
                } = drive_wide_signal
              ],
              checkpoint: "next-token",
              has_more?: false
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.collection.changes.list",
               %{checkpoint: "start-token"},
               context: context,
               credential_lease: lease
             )

    refute Map.has_key?(drive_wide_signal, :collection_id)

    assert {:ok,
            %{
              channel: %{channel_id: "channel-123"},
              checkpoint: "start-token",
              provider: "google_drive",
              provider_resource: "changes"
            } = drive_wide_watch} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.collection.watch",
               %{
                 channel_id: " channel-123 ",
                 address: " https://example.com/drive/webhook ",
                 token: "route=drive",
                 expiration_ms: 1_770_000_000_000
               },
               context: context,
               credential_lease: lease
             )

    refute Map.has_key?(drive_wide_watch, :collection_id)
    refute Map.has_key?(drive_wide_watch, :drive_id)

    assert {:ok,
            %{
              channel: %{
                channel_id: "channel-123",
                resource_id: "resource-123",
                resource_uri: "https://www.googleapis.com/drive/v3/changes"
              },
              checkpoint: "start-token",
              collection_id: "folder123",
              provider: "google_drive",
              provider_resource: "changes"
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.collection.watch",
               %{
                 collection_id: "folder123",
                 channel_id: " channel-123 ",
                 address: " https://example.com/drive/webhook ",
                 token: "route=drive",
                 expiration_ms: 1_770_000_000_000
               },
               context: context,
               credential_lease: lease
             )

    assert {:ok,
            %{
              signals: [matched_signal, unknown_signal, non_member_signal, second_page_signal],
              checkpoint: "collection-next",
              has_more?: false
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.collection.changes.list",
               %{checkpoint: "collection-token", collection_id: "folder123"},
               context: context,
               credential_lease: lease
             )

    assert %{
             provider: "google_drive",
             collection_id: "folder123",
             collection_match: "yes",
             provider_record_id: "file-in-folder",
             change_type: "updated",
             changed_at: "2026-05-05T12:00:00Z",
             removed?: false,
             record: %{id: "file-in-folder", parents: ["folder123"]}
           } = matched_signal

    assert %{
             provider: "google_drive",
             collection_id: "folder123",
             collection_match: "unknown",
             provider_record_id: "removed-file",
             change_type: "deleted",
             removed?: true
           } = unknown_signal

    assert %{
             collection_match: "no",
             provider_record_id: "other-file",
             record: %{parents: ["folder999"]}
           } = non_member_signal

    assert %{
             collection_match: "yes",
             provider_record_id: "second-page-file",
             record: %{name: "Forecast.pdf"}
           } = second_page_signal

    assert {:ok,
            %{
              channel: %{
                channel_id: "channel-123",
                resource_id: "resource-123",
                resource_uri: "https://www.googleapis.com/drive/v3/changes",
                token: "route=drive",
                expiration: "1770000000000"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.changes.watch",
               %{
                 page_token: "start-token",
                 channel_id: " channel-123 ",
                 address: " https://example.com/drive/webhook ",
                 token: "route=drive",
                 expiration_ms: 1_770_000_000_000
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes file watch through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              channel: %{
                channel_id: "file-channel-123",
                resource_id: "file-resource-123",
                resource_uri: "https://www.googleapis.com/drive/v3/files/file123"
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.watch",
               %{
                 file_id: "file123",
                 channel_id: "file-channel-123",
                 address: "https://example.com/drive/file-webhook"
               },
               context: context,
               credential_lease: lease
             )
  end

  test "invokes channel stop through injected client and lease" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              result: %{
                channel_id: "channel-123",
                resource_id: "resource-123",
                stopped?: true
              }
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.channel.stop",
               %{channel_id: "channel-123", resource_id: "resource-123"},
               context: context,
               credential_lease: lease
             )
  end

  test "watch actions validate Google channel requirements before client calls" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_drive_channel,
              details: %{field: :address}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.changes.watch",
               %{
                 page_token: "start-token",
                 channel_id: "channel-123",
                 address: "http://example.com/drive/webhook"
               },
               context: context,
               credential_lease: lease
             )

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :invalid_drive_channel,
              details: %{field: :channel_id, max_length: 64}
            }} =
             Connect.invoke(
               Drive.integration(),
               "google.drive.file.watch",
               %{
                 file_id: "file123",
                 channel_id: String.duplicate("a", 65),
                 address: "https://example.com/drive/webhook"
               },
               context: context,
               credential_lease: lease
             )
  end
end
