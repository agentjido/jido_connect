defmodule Jido.Connect.Google.DriveTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.Google.Drive
  alias Jido.Connect.Google.TestSupport.ConnectorContracts

  @drive_action_modules [
    Jido.Connect.Google.Drive.Actions.GetAbout,
    Jido.Connect.Google.Drive.Actions.ListFiles,
    Jido.Connect.Google.Drive.Actions.GetFile,
    Jido.Connect.Google.Drive.Actions.CreateFile,
    Jido.Connect.Google.Drive.Actions.CreateFolder,
    Jido.Connect.Google.Drive.Actions.UploadFile,
    Jido.Connect.Google.Drive.Actions.CopyFile,
    Jido.Connect.Google.Drive.Actions.UpdateFile,
    Jido.Connect.Google.Drive.Actions.ExportFile,
    Jido.Connect.Google.Drive.Actions.DownloadFile,
    Jido.Connect.Google.Drive.Actions.DeleteFile,
    Jido.Connect.Google.Drive.Actions.ListPermissions,
    Jido.Connect.Google.Drive.Actions.CreatePermission,
    Jido.Connect.Google.Drive.Actions.GetPermission,
    Jido.Connect.Google.Drive.Actions.UpdatePermission,
    Jido.Connect.Google.Drive.Actions.DeletePermission,
    Jido.Connect.Google.Drive.Actions.ListRevisions,
    Jido.Connect.Google.Drive.Actions.GetRevision,
    Jido.Connect.Google.Drive.Actions.UpdateRevision,
    Jido.Connect.Google.Drive.Actions.DeleteRevision,
    Jido.Connect.Google.Drive.Actions.ListComments,
    Jido.Connect.Google.Drive.Actions.GetComment,
    Jido.Connect.Google.Drive.Actions.CreateComment,
    Jido.Connect.Google.Drive.Actions.UpdateComment,
    Jido.Connect.Google.Drive.Actions.DeleteComment,
    Jido.Connect.Google.Drive.Actions.ListReplies,
    Jido.Connect.Google.Drive.Actions.GetReply,
    Jido.Connect.Google.Drive.Actions.CreateReply,
    Jido.Connect.Google.Drive.Actions.UpdateReply,
    Jido.Connect.Google.Drive.Actions.DeleteReply,
    Jido.Connect.Google.Drive.Actions.ListSharedDrives,
    Jido.Connect.Google.Drive.Actions.GetSharedDrive,
    Jido.Connect.Google.Drive.Actions.CreateSharedDrive,
    Jido.Connect.Google.Drive.Actions.UpdateSharedDrive,
    Jido.Connect.Google.Drive.Actions.DeleteSharedDrive,
    Jido.Connect.Google.Drive.Actions.HideSharedDrive,
    Jido.Connect.Google.Drive.Actions.UnhideSharedDrive,
    Jido.Connect.Google.Drive.Actions.GetStartPageToken,
    Jido.Connect.Google.Drive.Actions.ListChanges,
    Jido.Connect.Google.Drive.Actions.WatchCollection,
    Jido.Connect.Google.Drive.Actions.ListCollectionChanges,
    Jido.Connect.Google.Drive.Actions.WatchChanges,
    Jido.Connect.Google.Drive.Actions.WatchFile,
    Jido.Connect.Google.Drive.Actions.StopChannel
  ]

  @drive_dsl_fragments [
    Jido.Connect.Google.Drive.Actions.About,
    Jido.Connect.Google.Drive.Actions.Read,
    Jido.Connect.Google.Drive.Actions.Write,
    Jido.Connect.Google.Drive.Actions.FileContent,
    Jido.Connect.Google.Drive.Actions.Permissions,
    Jido.Connect.Google.Drive.Actions.Revisions,
    Jido.Connect.Google.Drive.Actions.Comments,
    Jido.Connect.Google.Drive.Actions.Replies,
    Jido.Connect.Google.Drive.Actions.SharedDrives,
    Jido.Connect.Google.Drive.Actions.Changes,
    Jido.Connect.Google.Drive.Actions.Collections,
    Jido.Connect.Google.Drive.Actions.Watch,
    Jido.Connect.Google.Drive.Triggers.Changes
  ]

  test "declares Google Drive provider metadata" do
    spec = Drive.integration()

    assert spec.id == :google_drive
    assert spec.package == :jido_connect_google_drive
    assert spec.name == "Google Drive"
    assert spec.tags == [:google, :workspace, :files, :productivity]

    capability_features = spec.capabilities |> Enum.map(& &1.feature) |> MapSet.new()

    assert MapSet.subset?(
             MapSet.new([
               :watch_collection,
               :list_collection_changes,
               :collection_changes,
               :collection_changes_push
             ]),
             capability_features
           )

    list_collection_changes_capability =
      Enum.find(spec.capabilities, &(&1.feature == :list_collection_changes))

    assert list_collection_changes_capability.metadata.generic_capability ==
             :list_collection_changes

    assert list_collection_changes_capability.metadata.tool_id ==
             "google.drive.collection.changes.list"

    assert list_collection_changes_capability.metadata.checkpoint_field == :checkpoint

    ConnectorContracts.assert_google_naming_and_catalog_conventions(Drive,
      id_prefix: "google.drive.",
      pack_id_prefix: "google_drive_",
      module_namespace: Jido.Connect.Google.Drive
    )

    auth_profiles = Map.new(spec.auth_profiles, &{&1.id, &1})

    assert %{user: %{kind: :oauth2}, service_account: %{kind: :service_account}} =
             auth_profiles

    assert %{
             id: :user,
             kind: :oauth2,
             refresh?: true,
             pkce?: true
           } = profile = auth_profiles.user

    assert "openid" in profile.default_scopes
    assert "https://www.googleapis.com/auth/drive.metadata.readonly" in profile.optional_scopes
    assert "https://www.googleapis.com/auth/drive" in profile.optional_scopes
    assert "https://www.googleapis.com/auth/drive.file" in profile.optional_scopes
    assert "https://www.googleapis.com/auth/drive.readonly" in profile.optional_scopes

    assert auth_profiles.service_account.setup == :google_service_account_jwt

    assert auth_profiles.service_account.credential_fields == [
             :client_email,
             :private_key,
             :private_key_id
           ]

    assert auth_profiles.domain_delegated_service_account.setup == :google_domain_wide_delegation

    assert auth_profiles.domain_delegated_service_account.credential_fields == [
             :client_email,
             :private_key,
             :private_key_id,
             :subject
           ]

    assert Enum.map(spec.actions, & &1.id) == [
             "google.drive.about.get",
             "google.drive.files.list",
             "google.drive.file.get",
             "google.drive.file.create",
             "google.drive.folder.create",
             "google.drive.file.upload",
             "google.drive.file.copy",
             "google.drive.file.update",
             "google.drive.file.export",
             "google.drive.file.download",
             "google.drive.file.delete",
             "google.drive.permissions.list",
             "google.drive.permission.create",
             "google.drive.permission.get",
             "google.drive.permission.update",
             "google.drive.permission.delete",
             "google.drive.revisions.list",
             "google.drive.revision.get",
             "google.drive.revision.update",
             "google.drive.revision.delete",
             "google.drive.comments.list",
             "google.drive.comment.get",
             "google.drive.comment.create",
             "google.drive.comment.update",
             "google.drive.comment.delete",
             "google.drive.replies.list",
             "google.drive.reply.get",
             "google.drive.reply.create",
             "google.drive.reply.update",
             "google.drive.reply.delete",
             "google.drive.shared_drives.list",
             "google.drive.shared_drive.get",
             "google.drive.shared_drive.create",
             "google.drive.shared_drive.update",
             "google.drive.shared_drive.delete",
             "google.drive.shared_drive.hide",
             "google.drive.shared_drive.unhide",
             "google.drive.changes.get_start_page_token",
             "google.drive.changes.list",
             "google.drive.collection.watch",
             "google.drive.collection.changes.list",
             "google.drive.changes.watch",
             "google.drive.file.watch",
             "google.drive.channel.stop"
           ]

    list_files = Enum.find(spec.actions, &(&1.id == "google.drive.files.list"))
    get_file = Enum.find(spec.actions, &(&1.id == "google.drive.file.get"))
    list_permissions = Enum.find(spec.actions, &(&1.id == "google.drive.permissions.list"))

    list_files_fields = Enum.find(list_files.input, &(&1.name == :fields))
    get_file_fields = Enum.find(get_file.input, &(&1.name == :fields))
    permission_fields = Enum.find(list_permissions.input, &(&1.name == :fields))

    list_files_permission_view =
      Enum.find(list_files.input, &(&1.name == :include_permissions_for_view))

    get_file_permission_view =
      Enum.find(get_file.input, &(&1.name == :include_permissions_for_view))

    assert list_files_fields.metadata.presets.with_permissions ==
             Drive.Fields.file_list_with_permissions()

    assert get_file_fields.metadata.presets.with_permissions ==
             Drive.Fields.file_with_permissions()

    assert permission_fields.metadata.presets.default ==
             Drive.Fields.permission_list()

    assert list_files_permission_view.enum == ["published"]
    assert get_file_permission_view.enum == ["published"]

    delete_action = Enum.find(spec.actions, &(&1.id == "google.drive.file.delete"))
    assert delete_action.risk == :destructive
    assert delete_action.confirmation == :always

    create_permission = Enum.find(spec.actions, &(&1.id == "google.drive.permission.create"))
    get_permission = Enum.find(spec.actions, &(&1.id == "google.drive.permission.get"))
    update_permission = Enum.find(spec.actions, &(&1.id == "google.drive.permission.update"))
    delete_permission = Enum.find(spec.actions, &(&1.id == "google.drive.permission.delete"))
    list_revisions = Enum.find(spec.actions, &(&1.id == "google.drive.revisions.list"))
    get_revision = Enum.find(spec.actions, &(&1.id == "google.drive.revision.get"))
    update_revision = Enum.find(spec.actions, &(&1.id == "google.drive.revision.update"))
    delete_revision = Enum.find(spec.actions, &(&1.id == "google.drive.revision.delete"))
    list_comments = Enum.find(spec.actions, &(&1.id == "google.drive.comments.list"))
    create_comment = Enum.find(spec.actions, &(&1.id == "google.drive.comment.create"))
    update_comment = Enum.find(spec.actions, &(&1.id == "google.drive.comment.update"))
    delete_comment = Enum.find(spec.actions, &(&1.id == "google.drive.comment.delete"))
    list_replies = Enum.find(spec.actions, &(&1.id == "google.drive.replies.list"))
    create_reply = Enum.find(spec.actions, &(&1.id == "google.drive.reply.create"))
    update_reply = Enum.find(spec.actions, &(&1.id == "google.drive.reply.update"))
    delete_reply = Enum.find(spec.actions, &(&1.id == "google.drive.reply.delete"))
    list_shared_drives = Enum.find(spec.actions, &(&1.id == "google.drive.shared_drives.list"))
    create_shared_drive = Enum.find(spec.actions, &(&1.id == "google.drive.shared_drive.create"))
    update_shared_drive = Enum.find(spec.actions, &(&1.id == "google.drive.shared_drive.update"))
    delete_shared_drive = Enum.find(spec.actions, &(&1.id == "google.drive.shared_drive.delete"))
    hide_shared_drive = Enum.find(spec.actions, &(&1.id == "google.drive.shared_drive.hide"))
    assert create_permission.risk == :external_write
    assert create_permission.confirmation == :always
    assert get_permission.risk == :read
    assert update_permission.risk == :external_write
    assert update_permission.confirmation == :always
    assert delete_permission.risk == :destructive
    assert delete_permission.confirmation == :always
    assert list_revisions.risk == :read
    assert get_revision.risk == :read
    assert update_revision.risk == :write
    assert update_revision.confirmation == :required_for_ai
    assert delete_revision.risk == :destructive
    assert delete_revision.confirmation == :always
    assert list_comments.risk == :read
    assert create_comment.risk == :external_write
    assert create_comment.confirmation == :always
    assert update_comment.risk == :write
    assert update_comment.confirmation == :required_for_ai
    assert delete_comment.risk == :destructive
    assert delete_comment.confirmation == :always
    assert list_replies.risk == :read
    assert create_reply.risk == :external_write
    assert create_reply.confirmation == :always
    assert update_reply.risk == :write
    assert update_reply.confirmation == :required_for_ai
    assert delete_reply.risk == :destructive
    assert delete_reply.confirmation == :always
    assert list_shared_drives.risk == :read
    assert create_shared_drive.risk == :write
    assert create_shared_drive.confirmation == :required_for_ai
    assert update_shared_drive.risk == :write
    assert update_shared_drive.confirmation == :required_for_ai
    assert delete_shared_drive.risk == :destructive
    assert delete_shared_drive.confirmation == :always
    assert hide_shared_drive.risk == :write
    assert hide_shared_drive.confirmation == :required_for_ai

    get_start_page_token =
      Enum.find(spec.actions, &(&1.id == "google.drive.changes.get_start_page_token"))

    list_changes = Enum.find(spec.actions, &(&1.id == "google.drive.changes.list"))
    watch_collection = Enum.find(spec.actions, &(&1.id == "google.drive.collection.watch"))

    list_collection_changes =
      Enum.find(spec.actions, &(&1.id == "google.drive.collection.changes.list"))

    watch_changes = Enum.find(spec.actions, &(&1.id == "google.drive.changes.watch"))
    watch_file = Enum.find(spec.actions, &(&1.id == "google.drive.file.watch"))
    stop_channel = Enum.find(spec.actions, &(&1.id == "google.drive.channel.stop"))

    assert get_start_page_token.risk == :read
    assert list_changes.risk == :read
    assert watch_collection.risk == :write
    assert list_collection_changes.risk == :read
    assert watch_changes.risk == :write
    assert watch_file.risk == :write
    assert stop_channel.risk == :write
    assert watch_collection.confirmation == :required_for_ai
    assert watch_changes.confirmation == :required_for_ai
    assert watch_file.confirmation == :required_for_ai
    assert stop_channel.confirmation == :required_for_ai

    create_permission_fields = Enum.find(create_permission.input, &(&1.name == :fields))
    get_permission_fields = Enum.find(get_permission.input, &(&1.name == :fields))
    list_revisions_fields = Enum.find(list_revisions.input, &(&1.name == :fields))
    get_revision_fields = Enum.find(get_revision.input, &(&1.name == :fields))
    list_comments_fields = Enum.find(list_comments.input, &(&1.name == :fields))
    create_comment_fields = Enum.find(create_comment.input, &(&1.name == :fields))
    list_replies_fields = Enum.find(list_replies.input, &(&1.name == :fields))
    create_reply_fields = Enum.find(create_reply.input, &(&1.name == :fields))
    list_shared_drives_fields = Enum.find(list_shared_drives.input, &(&1.name == :fields))
    create_shared_drive_fields = Enum.find(create_shared_drive.input, &(&1.name == :fields))

    assert create_permission_fields.metadata.presets.default ==
             Drive.Fields.permission_metadata()

    assert get_permission_fields.metadata.presets.default ==
             Drive.Fields.permission_metadata()

    assert list_revisions_fields.metadata.presets.default ==
             Drive.Fields.revision_list()

    assert get_revision_fields.metadata.presets.default ==
             Drive.Fields.revision_metadata()

    assert list_comments_fields.metadata.presets.default ==
             Drive.Fields.comment_list()

    assert create_comment_fields.metadata.presets.default ==
             Drive.Fields.comment_metadata()

    assert list_replies_fields.metadata.presets.default ==
             Drive.Fields.reply_list()

    assert create_reply_fields.metadata.presets.default ==
             Drive.Fields.reply_metadata()

    assert list_shared_drives_fields.metadata.presets.default ==
             Drive.Fields.shared_drive_list()

    assert create_shared_drive_fields.metadata.presets.default ==
             Drive.Fields.shared_drive_metadata()

    for operation <- spec.actions ++ spec.triggers do
      assert operation.auth_profile == :user

      assert operation.auth_profiles == [
               :user,
               :service_account,
               :domain_delegated_service_account
             ]
    end

    assert Enum.find(create_permission.input, &(&1.name == :type)).enum == [
             "user",
             "group",
             "domain",
             "anyone"
           ]

    assert {:ok,
            %{
              id: "google.drive.file.changed",
              kind: :poll,
              checkpoint: :page_token,
              dedupe: %{key: [:change_type, :file_id, :drive_id, :removed, :time]},
              scope_resolver: Jido.Connect.Google.Drive.ScopeResolver
            }} =
             Connect.trigger(spec, "google.drive.file.changed")

    assert {:ok,
            %{
              id: "google.drive.file.changed.push",
              kind: :webhook,
              dedupe: %{key: [:channel_id, :resource_id, :message_number]},
              verification: %{
                kind: :google_drive_channel,
                token: :host_verified,
                headers: :x_goog_channel
              },
              scope_resolver: Jido.Connect.Google.Drive.ScopeResolver
            }} =
             Connect.trigger(spec, "google.drive.file.changed.push")

    assert {:ok,
            %{
              id: "google.drive.collection.changes",
              kind: :poll,
              checkpoint: :checkpoint,
              dedupe: %{key: [:collection_id, :change_type, :provider_record_id, :changed_at]},
              scope_resolver: Jido.Connect.Google.Drive.ScopeResolver
            }} =
             Connect.trigger(spec, "google.drive.collection.changes")

    assert {:ok,
            %{
              id: "google.drive.collection.changes.push",
              kind: :webhook,
              dedupe: %{key: [:channel_id, :resource_id, :message_number]},
              verification: %{
                kind: :google_drive_channel,
                token: :host_verified,
                headers: :x_goog_channel
              },
              scope_resolver: Jido.Connect.Google.Drive.ScopeResolver
            }} =
             Connect.trigger(spec, "google.drive.collection.changes.push")
  end

  test "compiles generated Jido modules for actions, sensors, and plugin" do
    ConnectorContracts.assert_generated_surface(Drive,
      otp_app: :jido_connect_google_drive,
      action_modules: @drive_action_modules,
      sensor_specs: [
        %{
          module: Jido.Connect.Google.Drive.Sensors.FileChanged,
          name: "google_drive_file_changed",
          trigger_id: "google.drive.file.changed",
          signal_type: "google.drive.file.changed"
        },
        %{
          module: Jido.Connect.Google.Drive.Sensors.CollectionChanges,
          name: "google_drive_collection_changes",
          trigger_id: "google.drive.collection.changes",
          signal_type: "google.drive.collection.changes"
        },
        %{
          module: Jido.Connect.Google.Drive.Sensors.FileChangedPush,
          name: "google_drive_file_changed_push",
          trigger_id: "google.drive.file.changed.push",
          signal_type: "google.drive.file.changed.push"
        },
        %{
          module: Jido.Connect.Google.Drive.Sensors.CollectionChangesPush,
          name: "google_drive_collection_changes_push",
          trigger_id: "google.drive.collection.changes.push",
          signal_type: "google.drive.collection.changes.push"
        }
      ],
      plugin_module: Jido.Connect.Google.Drive.Plugin,
      plugin_name: "google_drive"
    )

    ConnectorContracts.assert_catalog_pack_delegates(Drive,
      readonly_pack: :google_drive_readonly,
      file_writer_pack: :google_drive_file_writer,
      watch_pack: :google_drive_watch
    )

    ConnectorContracts.assert_plugin_tool_availability(Drive)
  end

  test "loads Drive Spark DSL fragments" do
    ConnectorContracts.assert_spark_fragments(@drive_dsl_fragments)
  end

  test "resolves Drive scopes for broad grants and operation shapes" do
    resolver = Jido.Connect.Google.Drive.ScopeResolver

    ConnectorContracts.assert_scope_resolver_shape(resolver, [
      "https://www.googleapis.com/auth/drive.metadata.readonly"
    ])

    assert resolver.required_scopes(
             %{id: "google.drive.file.update"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/drive.readonly"]}
           ) == ["https://www.googleapis.com/auth/drive.file"]

    assert resolver.required_scopes(
             %{action_id: "google.drive.file.export"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/drive.file"]}
           ) == ["https://www.googleapis.com/auth/drive.file"]

    assert resolver.required_scopes(
             %{id: "google.drive.file.export"},
             %{},
             %{scopes: []}
           ) == ["https://www.googleapis.com/auth/drive.readonly"]

    assert resolver.required_scopes(
             %{id: "google.drive.comments.list"},
             %{},
             %{scopes: []}
           ) == ["https://www.googleapis.com/auth/drive.readonly"]

    assert resolver.required_scopes(
             %{id: "google.drive.shared_drive.create"},
             %{},
             %{scopes: []}
           ) == ["https://www.googleapis.com/auth/drive"]

    assert resolver.required_scopes(
             %{id: "google.drive.changes.watch"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/drive.file"]}
           ) == ["https://www.googleapis.com/auth/drive.file"]

    assert resolver.required_scopes(
             %{id: "google.drive.collection.watch"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/drive.file"]}
           ) == ["https://www.googleapis.com/auth/drive.file"]

    assert resolver.required_scopes(
             %{id: "google.drive.changes.get_start_page_token"},
             %{},
             %{scopes: []}
           ) == ["https://www.googleapis.com/auth/drive.metadata.readonly"]

    assert resolver.required_scopes(
             %{id: "google.drive.changes.list"},
             %{},
             %{scopes: ["https://www.googleapis.com/auth/drive.readonly"]}
           ) == ["https://www.googleapis.com/auth/drive.readonly"]

    assert resolver.required_scopes(%{}, %{}, %{}) == [
             "https://www.googleapis.com/auth/drive.metadata.readonly"
           ]
  end
end
