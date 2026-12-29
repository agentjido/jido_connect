defmodule Jido.Connect.Google.Drive.TestSupport.FakeDriveClient do
  @moduledoc false

  alias Jido.Connect
  alias Jido.Connect.Google.Drive
  alias Jido.Connect.TestSupport.LiveSmoke

  alias Jido.Connect.Google.Drive.Client.Response

  # The query the live test listed the starred file and its unstarred twin
  # with, and their `files.get` recordings by file ID.
  @selection_query "'18wQ5cSzJVV4Hpxmx_okyZi1-Oo1T10wy' in parents and trashed = false " <>
                     "and (name = 'jcl-live starred.txt' or name = 'jcl-live unstarred.txt')"
  @recorded_files %{
    "1JphxvbpUOuOhN326OEz9UnJqtAy99n4l" => "file_get_starred",
    "1cihn1Qw5ruqogYtAdjOkPWeA3f2KhwK-" => "file_get_unstarred"
  }

  def selection_query, do: @selection_query

  def get_about(%{}, "token") do
    {:ok,
     Drive.About.new!(%{
       user: %{"emailAddress" => "owner@example.com"},
       storage_quota: %{"limit" => "1000", "usage" => "25"}
     })}
  end

  def list_files(
        %{
          query: "mimeType = 'application/pdf'",
          page_size: 25,
          spaces: "drive",
          include_items_from_all_drives: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       files: [
         Drive.File.new!(%{
           file_id: "file123",
           name: "Budget.pdf",
           mime_type: "application/pdf",
           parents: ["folder123"]
         })
       ],
       next_page_token: "next"
     }}
  end

  # The two recorded pages of the starred file and its unstarred twin, one
  # file per page, through the response handling of Client.list_files/2.
  def list_files(
        %{
          query: @selection_query,
          page_size: 1,
          spaces: "drive",
          include_items_from_all_drives: false,
          supports_all_drives: false
        } = params,
        "token"
      ) do
    first_page = recorded("files_list_starred")
    next_page_token = first_page["nextPageToken"]

    page =
      case Map.get(params, :page_token) do
        nil -> first_page
        ^next_page_token -> recorded("files_list_starred.2")
      end

    Response.handle_file_list_response(recorded_response(page))
  end

  # The starred file and its unstarred twin from their recorded `files.get`
  # responses, through the response handling of Client.get_file/2.
  def get_file(%{file_id: file_id, supports_all_drives: false}, "token")
      when is_map_key(@recorded_files, file_id) do
    @recorded_files
    |> Map.fetch!(file_id)
    |> recorded()
    |> recorded_response()
    |> Response.handle_file_response()
  end

  def get_file(
        %{file_id: "file123", supports_all_drives: false},
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "file123",
       name: "Budget.pdf",
       mime_type: "application/pdf",
       parents: ["folder123"]
     })}
  end

  def get_file(
        %{
          file_id: "folder123",
          fields: "id,name,mimeType,driveId",
          supports_all_drives: true
        },
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "folder123",
       name: "Reports",
       mime_type: "application/vnd.google-apps.folder"
     })}
  end

  def create_file(
        %{
          name: "Notes",
          mime_type: "text/plain",
          parents: ["folder123"],
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "created123",
       name: "Notes",
       mime_type: "text/plain",
       parents: ["folder123"]
     })}
  end

  def upload_file(
        %{
          name: "Notes",
          content: "hello",
          mime_type: "text/plain",
          parents: ["folder123"],
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "uploaded123",
       name: "Notes",
       mime_type: "text/plain",
       parents: ["folder123"]
     })}
  end

  def upload_file(
        %{
          name: "Image",
          content: <<0, 255>>,
          mime_type: "application/octet-stream",
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "image123",
       name: "Image",
       mime_type: "application/octet-stream"
     })}
  end

  def create_folder(
        %{name: "Reports", parents: ["root"], supports_all_drives: false},
        "token"
      ) do
    {:ok,
     Drive.Folder.new!(%{
       folder_id: "folder456",
       name: "Reports",
       parents: ["root"]
     })}
  end

  def copy_file(
        %{
          file_id: "file123",
          name: "Budget Copy.pdf",
          parents: ["folder123"],
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "copy123",
       name: "Budget Copy.pdf",
       mime_type: "application/pdf",
       parents: ["folder123"]
     })}
  end

  def update_file(
        %{file_id: "file123", name: "Renamed.pdf", supports_all_drives: false},
        "token"
      ) do
    {:ok,
     Drive.File.new!(%{
       file_id: "file123",
       name: "Renamed.pdf",
       mime_type: "application/pdf",
       parents: ["folder123"]
     })}
  end

  def export_file(
        %{file_id: "file123", mime_type: "text/csv", supports_all_drives: false},
        "token"
      ) do
    {:ok,
     %{
       file_id: "file123",
       mime_type: "text/csv",
       content: "name,total\nBudget,10\n",
       encoding: "utf-8",
       binary: false,
       size: 21
     }}
  end

  def download_file(%{file_id: "file123", supports_all_drives: false}, "token") do
    {:ok,
     %{
       file_id: "file123",
       mime_type: "application/pdf",
       content_base64: "AAEC",
       encoding: "base64",
       binary: true,
       size: 3
     }}
  end

  def delete_file(%{file_id: "file123", supports_all_drives: false}, "token") do
    {:ok, %{file_id: "file123", deleted?: true}}
  end

  def list_permissions(
        %{
          file_id: "file123",
          page_size: 100,
          supports_all_drives: false,
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok,
     %{
       permissions: [
         Drive.Permission.new!(%{
           permission_id: "perm123",
           type: "user",
           role: "reader",
           email_address: "reader@example.com"
         })
       ],
       next_page_token: "next-perm"
     }}
  end

  def create_permission(
        %{
          file_id: "file123",
          type: "user",
          role: "reader",
          email_address: "reader@example.com",
          transfer_ownership: false,
          supports_all_drives: false,
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok,
     Drive.Permission.new!(%{
       permission_id: "perm456",
       type: "user",
       role: "reader",
       email_address: "reader@example.com"
     })}
  end

  def get_permission(
        %{
          file_id: "file123",
          permission_id: "perm123",
          supports_all_drives: false,
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok,
     Drive.Permission.new!(%{
       permission_id: "perm123",
       type: "user",
       role: "reader",
       email_address: "reader@example.com"
     })}
  end

  def update_permission(
        %{
          file_id: "file123",
          permission_id: "perm123",
          role: "writer",
          transfer_ownership: false,
          supports_all_drives: false,
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok,
     Drive.Permission.new!(%{
       permission_id: "perm123",
       type: "user",
       role: "writer",
       email_address: "reader@example.com"
     })}
  end

  def delete_permission(
        %{
          file_id: "file123",
          permission_id: "perm123",
          supports_all_drives: false,
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok, %{file_id: "file123", permission_id: "perm123", deleted?: true}}
  end

  def list_revisions(%{file_id: "file123", page_size: 100}, "token") do
    {:ok,
     %{
       revisions: [
         Drive.Revision.new!(%{
           revision_id: "rev1",
           mime_type: "application/pdf",
           keep_forever?: false,
           modified_time: "2026-05-05T12:00:00Z"
         })
       ],
       next_page_token: "next-rev"
     }}
  end

  def get_revision(
        %{file_id: "file123", revision_id: "rev1", acknowledge_abuse: false},
        "token"
      ) do
    {:ok,
     Drive.Revision.new!(%{
       revision_id: "rev1",
       mime_type: "application/pdf",
       keep_forever?: false,
       modified_time: "2026-05-05T12:00:00Z"
     })}
  end

  def update_revision(
        %{file_id: "file123", revision_id: "rev1", keep_forever: true},
        "token"
      ) do
    {:ok,
     Drive.Revision.new!(%{
       revision_id: "rev1",
       mime_type: "application/pdf",
       keep_forever?: true,
       modified_time: "2026-05-05T12:00:00Z"
     })}
  end

  def delete_revision(%{file_id: "file123", revision_id: "rev1"}, "token") do
    {:ok, %{file_id: "file123", revision_id: "rev1", deleted?: true}}
  end

  def list_comments(
        %{file_id: "file123", include_deleted: false, page_size: 100},
        "token"
      ) do
    {:ok,
     %{
       comments: [
         Drive.Comment.new!(%{
           comment_id: "comment123",
           content: "Looks good",
           resolved?: false
         })
       ],
       next_page_token: "next-comment"
     }}
  end

  def get_comment(
        %{file_id: "file123", comment_id: "comment123", include_deleted: false},
        "token"
      ) do
    {:ok,
     Drive.Comment.new!(%{
       comment_id: "comment123",
       content: "Looks good",
       resolved?: false
     })}
  end

  def create_comment(%{file_id: "file123", content: "Looks good"}, "token") do
    {:ok,
     Drive.Comment.new!(%{
       comment_id: "comment456",
       content: "Looks good",
       resolved?: false
     })}
  end

  def update_comment(
        %{file_id: "file123", comment_id: "comment123", content: "Updated"},
        "token"
      ) do
    {:ok,
     Drive.Comment.new!(%{
       comment_id: "comment123",
       content: "Updated",
       resolved?: false
     })}
  end

  def delete_comment(%{file_id: "file123", comment_id: "comment123"}, "token") do
    {:ok, %{file_id: "file123", comment_id: "comment123", deleted?: true}}
  end

  def list_replies(
        %{file_id: "file123", comment_id: "comment123", include_deleted: false, page_size: 100},
        "token"
      ) do
    {:ok,
     %{
       replies: [
         Drive.Reply.new!(%{
           reply_id: "reply123",
           content: "Agreed"
         })
       ],
       next_page_token: "next-reply"
     }}
  end

  def get_reply(
        %{
          file_id: "file123",
          comment_id: "comment123",
          reply_id: "reply123",
          include_deleted: false
        },
        "token"
      ) do
    {:ok,
     Drive.Reply.new!(%{
       reply_id: "reply123",
       content: "Agreed"
     })}
  end

  def create_reply(%{file_id: "file123", comment_id: "comment123", content: "Agreed"}, "token") do
    {:ok,
     Drive.Reply.new!(%{
       reply_id: "reply456",
       content: "Agreed"
     })}
  end

  def update_reply(
        %{
          file_id: "file123",
          comment_id: "comment123",
          reply_id: "reply123",
          content: "Updated"
        },
        "token"
      ) do
    {:ok,
     Drive.Reply.new!(%{
       reply_id: "reply123",
       content: "Updated"
     })}
  end

  def delete_reply(
        %{file_id: "file123", comment_id: "comment123", reply_id: "reply123"},
        "token"
      ) do
    {:ok, %{file_id: "file123", comment_id: "comment123", reply_id: "reply123", deleted?: true}}
  end

  def list_shared_drives(%{page_size: 100, use_domain_admin_access: false}, "token") do
    {:ok,
     %{
       shared_drives: [
         Drive.SharedDrive.new!(%{
           shared_drive_id: "drive123",
           name: "Team Drive"
         })
       ],
       next_page_token: "next-drive"
     }}
  end

  def get_shared_drive(%{shared_drive_id: "drive123", use_domain_admin_access: false}, "token") do
    {:ok,
     Drive.SharedDrive.new!(%{
       shared_drive_id: "drive123",
       name: "Team Drive"
     })}
  end

  def create_shared_drive(%{request_id: "request-123", name: "Team Drive"}, "token") do
    {:ok,
     Drive.SharedDrive.new!(%{
       shared_drive_id: "drive123",
       name: "Team Drive"
     })}
  end

  def update_shared_drive(
        %{
          shared_drive_id: "drive123",
          name: "Team Drive Renamed",
          use_domain_admin_access: false
        },
        "token"
      ) do
    {:ok,
     Drive.SharedDrive.new!(%{
       shared_drive_id: "drive123",
       name: "Team Drive Renamed"
     })}
  end

  def delete_shared_drive(
        %{
          shared_drive_id: "drive123",
          use_domain_admin_access: false,
          allow_item_deletion: false
        },
        "token"
      ) do
    {:ok, %{shared_drive_id: "drive123", deleted?: true}}
  end

  def hide_shared_drive(%{shared_drive_id: "drive123"}, "token") do
    {:ok,
     Drive.SharedDrive.new!(%{
       shared_drive_id: "drive123",
       name: "Team Drive",
       hidden?: true
     })}
  end

  def unhide_shared_drive(%{shared_drive_id: "drive123"}, "token") do
    {:ok,
     Drive.SharedDrive.new!(%{
       shared_drive_id: "drive123",
       name: "Team Drive",
       hidden?: false
     })}
  end

  def watch_changes(
        %{
          page_token: "start-token",
          channel_id: "channel-123",
          address: "https://example.com/drive/webhook",
          channel_type: "web_hook",
          token: "route=drive",
          expiration_ms: 1_770_000_000_000,
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.Channel.new!(%{
       channel_id: "channel-123",
       resource_id: "resource-123",
       resource_uri: "https://www.googleapis.com/drive/v3/changes",
       token: "route=drive",
       expiration: "1770000000000",
       kind: "api#channel"
     })}
  end

  def watch_file(
        %{
          file_id: "file123",
          channel_id: "file-channel-123",
          address: "https://example.com/drive/file-webhook",
          channel_type: "web_hook",
          acknowledge_abuse: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     Drive.Channel.new!(%{
       channel_id: "file-channel-123",
       resource_id: "file-resource-123",
       resource_uri: "https://www.googleapis.com/drive/v3/files/file123",
       kind: "api#channel"
     })}
  end

  def stop_channel(
        %{channel_id: "channel-123", resource_id: "resource-123"},
        "token"
      ) do
    {:ok, %{channel_id: "channel-123", resource_id: "resource-123", stopped?: true}}
  end

  def get_start_page_token(%{supports_all_drives: false}, "token") do
    {:ok, %{start_page_token: "start-token"}}
  end

  def list_changes(
        %{
          page_token: "start-token",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [
         Drive.Change.new!(%{
           file_id: "file123",
           removed?: false,
           time: "2026-05-05T12:00:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "file123",
               name: "Budget.pdf",
               mime_type: "application/pdf"
             })
         })
       ],
       new_start_page_token: "next-token"
     }}
  end

  def list_changes(
        %{
          page_token: "collection-token",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [
         Drive.Change.new!(%{
           file_id: "file-in-folder",
           removed?: false,
           time: "2026-05-05T12:00:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "file-in-folder",
               name: "Budget.pdf",
               mime_type: "application/pdf",
               parents: ["folder123"]
             })
         }),
         Drive.Change.new!(%{
           file_id: "removed-file",
           removed?: true,
           time: "2026-05-05T12:01:00Z",
           change_type: "file"
         }),
         Drive.Change.new!(%{
           file_id: "other-file",
           removed?: false,
           time: "2026-05-05T12:02:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "other-file",
               name: "Other.pdf",
               mime_type: "application/pdf",
               parents: ["folder999"]
             })
         })
       ],
       next_page_token: "collection-page-2"
     }}
  end

  def list_changes(
        %{
          page_token: "collection-page-2",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [
         Drive.Change.new!(%{
           file_id: "second-page-file",
           removed?: false,
           time: "2026-05-05T12:03:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "second-page-file",
               name: "Forecast.pdf",
               mime_type: "application/pdf",
               parents: ["folder123"]
             })
         })
       ],
       new_start_page_token: "collection-next"
     }}
  end

  def list_changes(
        %{
          page_token: "paged-start",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [
         Drive.Change.new!(%{
           file_id: "file123",
           removed?: false,
           time: "2026-05-05T12:00:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "file123",
               name: "Budget.pdf",
               mime_type: "application/pdf"
             })
         })
       ],
       next_page_token: "page-2"
     }}
  end

  def list_changes(
        %{
          page_token: "page-2",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [
         Drive.Change.new!(%{
           file_id: "file123",
           removed?: false,
           time: "2026-05-05T12:00:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "file123",
               name: "Budget duplicate.pdf",
               mime_type: "application/pdf"
             })
         }),
         Drive.Change.new!(%{
           file_id: "file456",
           removed?: false,
           time: "2026-05-05T12:05:00Z",
           change_type: "file",
           file:
             Drive.File.new!(%{
               file_id: "file456",
               name: "Forecast.pdf",
               mime_type: "application/pdf"
             })
         })
       ],
       new_start_page_token: "paged-next-token"
     }}
  end

  def list_changes(
        %{
          page_token: "expired-token",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:error,
     Connect.Error.provider("Google API request failed",
       provider: :google,
       reason: :http_error,
       status: 410,
       details: %{message: "Start page token is no longer valid"}
     )}
  end

  def list_changes(
        %{
          page_token: "minimal-change",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok,
     %{
       changes: [%{file_id: "file-minimal"}],
       new_start_page_token: "minimal-next-token"
     }}
  end

  def list_changes(
        %{
          page_token: "loop-token",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok, %{changes: [], next_page_token: "loop-page"}}
  end

  def list_changes(
        %{
          page_token: "loop-page",
          page_size: 100,
          spaces: "drive",
          include_items_from_all_drives: false,
          include_removed: true,
          restrict_to_my_drive: false,
          supports_all_drives: false
        },
        "token"
      ) do
    {:ok, %{changes: [], next_page_token: "loop-page"}}
  end

  defp recorded(name), do: LiveSmoke.fixture!(:google_drive, name)

  # Drive answered every recorded request used here with status 200.
  defp recorded_response(body), do: {:ok, %{status: 200, body: body}}
end

defmodule Jido.Connect.Google.Drive.TestSupport.ActionRuntime do
  @moduledoc false

  # Scopes, connections and leases shared by the Drive action and sensor tests.

  alias Jido.Connect
  alias Jido.Connect.Google.Drive.TestSupport.FakeDriveClient

  def write_scopes do
    [
      "openid",
      "email",
      "profile",
      "https://www.googleapis.com/auth/drive.file"
    ]
  end

  def read_content_scopes do
    [
      "openid",
      "email",
      "profile",
      "https://www.googleapis.com/auth/drive.readonly"
    ]
  end

  def full_drive_scopes do
    [
      "openid",
      "email",
      "profile",
      "https://www.googleapis.com/auth/drive"
    ]
  end

  def context_and_lease(opts \\ []) do
    scopes =
      Keyword.get(opts, :scopes, [
        "openid",
        "email",
        "profile",
        "https://www.googleapis.com/auth/drive.metadata.readonly"
      ])

    profile = Keyword.get(opts, :profile, :user)
    owner_type = Keyword.get(opts, :owner_type, :app_user)
    owner_id = Keyword.get(opts, :owner_id, "user_1")

    connection =
      Connect.Connection.new!(%{
        id: "conn_1",
        provider: :google,
        profile: profile,
        tenant_id: "tenant_1",
        owner_type: owner_type,
        owner_id: owner_id,
        status: :connected,
        scopes: scopes
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant_1",
        actor: %{id: "user_1", type: :user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.new!(%{
        connection_id: "conn_1",
        provider: :google,
        profile: profile,
        expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
        fields: %{access_token: "token", google_drive_client: FakeDriveClient},
        scopes: scopes
      })

    {context, lease}
  end
end
