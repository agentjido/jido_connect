defmodule Jido.Connect.Google.Drive.ChangePollTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Google.Drive.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Google.Drive

  test "file change poll initializes checkpoint without replaying history" do
    {context, lease} = context_and_lease()

    assert {:ok, %{signals: [], checkpoint: "start-token"}} =
             Connect.poll(
               Drive.integration(),
               "google.drive.file.changed",
               %{},
               context: context,
               credential_lease: lease
             )
  end

  test "file change poll emits normalized changes and advances checkpoint" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              signals: [
                %{
                  file_id: "file123",
                  removed: false,
                  time: "2026-05-05T12:00:00Z",
                  change_type: "file",
                  file: %{file_id: "file123", name: "Budget.pdf"}
                }
              ],
              checkpoint: "next-token"
            }} =
             Connect.poll(
               Drive.integration(),
               "google.drive.file.changed",
               %{},
               context: context,
               credential_lease: lease,
               checkpoint: "start-token"
             )
  end

  test "file change poll drains pages, dedupes changes, and advances checkpoint" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              signals: [
                %{
                  file_id: "file123",
                  file: %{name: "Budget.pdf"}
                },
                %{
                  file_id: "file456",
                  file: %{name: "Forecast.pdf"}
                }
              ],
              checkpoint: "paged-next-token"
            }} =
             Connect.poll(
               Drive.integration(),
               "google.drive.file.changed",
               %{},
               context: context,
               credential_lease: lease,
               checkpoint: "paged-start"
             )
  end

  test "file change poll surfaces expired change tokens as checkpoint errors" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ProviderError{
              provider: :google,
              reason: :checkpoint_expired,
              status: 410,
              details: %{
                checkpoint: "expired-token",
                checkpoint_reset: %{
                  action: :clear_checkpoint,
                  behavior: :initialize_without_replay
                }
              }
            }} =
             Connect.poll(
               Drive.integration(),
               "google.drive.file.changed",
               %{},
               context: context,
               credential_lease: lease,
               checkpoint: "expired-token"
             )
  end

  test "file change poll surfaces repeated page tokens with reset guidance" do
    {context, lease} = context_and_lease()

    assert {:error,
            %Connect.Error.ProviderError{
              provider: :google,
              reason: :invalid_response,
              details: %{
                next_page_token: "loop-page",
                checkpoint_reset: %{
                  action: :clear_checkpoint,
                  behavior: :initialize_without_replay
                }
              }
            }} =
             Connect.poll(
               Drive.integration(),
               "google.drive.file.changed",
               %{},
               context: context,
               credential_lease: lease,
               checkpoint: "loop-token"
             )
  end

  test "collection changes poll initializes checkpoint without replaying history" do
    {context, lease} = context_and_lease()

    assert {:ok, %{signals: [], checkpoint: "start-token"}} =
             Connect.poll(
               Drive.integration(),
               "google.drive.collection.changes",
               %{collection_id: "folder123"},
               context: context,
               credential_lease: lease
             )
  end

  test "collection changes poll drains pages and emits provider-neutral signals" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              signals: [matched_signal, unknown_signal, non_member_signal, second_page_signal],
              checkpoint: "collection-next"
            }} =
             Connect.poll(
               Drive.integration(),
               "google.drive.collection.changes",
               %{collection_id: "folder123"},
               context: context,
               credential_lease: lease,
               checkpoint: "collection-token"
             )

    assert %{
             collection_id: "folder123",
             collection_match: "yes",
             provider: "google_drive",
             provider_record_id: "file-in-folder",
             change_type: "updated",
             removed?: false,
             record: %{id: "file-in-folder", name: "Budget.pdf", parents: ["folder123"]}
           } = matched_signal

    assert %{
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
             provider_record_id: "second-page-file"
           } = second_page_signal
  end
end
