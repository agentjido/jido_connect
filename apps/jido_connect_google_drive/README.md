# Jido Connect Google Drive

Google Drive provider package for Jido Connect.

This package depends on `jido_connect_google` for shared Google OAuth,
transport, scope, and account behavior. It keeps Drive-specific DSL, handlers,
schemas, normalized structs, and tests in this package.

## Actions

- `google.drive.about.get`
- `google.drive.files.list`
- `google.drive.file.get`
- `google.drive.file.create`
- `google.drive.folder.create`
- `google.drive.file.upload`
- `google.drive.file.copy`
- `google.drive.file.update`
- `google.drive.file.export`
- `google.drive.file.download`
- `google.drive.file.delete`
- `google.drive.storage.items.list`
- `google.drive.storage.item.get`
- `google.drive.storage.item.move`
- `google.drive.permissions.list`
- `google.drive.permission.create`
- `google.drive.permission.get`
- `google.drive.permission.update`
- `google.drive.permission.delete`
- `google.drive.revisions.list`
- `google.drive.revision.get`
- `google.drive.revision.update`
- `google.drive.revision.delete`
- `google.drive.comments.list`
- `google.drive.comment.get`
- `google.drive.comment.create`
- `google.drive.comment.update`
- `google.drive.comment.delete`
- `google.drive.replies.list`
- `google.drive.reply.get`
- `google.drive.reply.create`
- `google.drive.reply.update`
- `google.drive.reply.delete`
- `google.drive.shared_drives.list`
- `google.drive.shared_drive.get`
- `google.drive.shared_drive.create`
- `google.drive.shared_drive.update`
- `google.drive.shared_drive.delete`
- `google.drive.shared_drive.hide`
- `google.drive.shared_drive.unhide`
- `google.drive.changes.watch`
- `google.drive.file.watch`
- `google.drive.channel.stop`

## Triggers

- `google.drive.file.changed`
- `google.drive.file.changed.push`

The change poller initializes from Drive `startPageToken` without replaying
history, then advances checkpoints through `nextPageToken` or
`newStartPageToken`.

The push trigger normalizes Google Drive `X-Goog-*` channel headers for
notifications created with `google.drive.changes.watch` or
`google.drive.file.watch`. Hosts remain responsible for verifying the HTTPS
delivery and the channel token before calling the normalizer.

Drive channels are provider resources. There is no automatic renew endpoint;
renewal is modeled as creating a replacement watch channel with a new
`channel_id`, then stopping the old channel with `google.drive.channel.stop`.

## Auth Profiles

Drive declares user OAuth and Google service-account profiles:

- `:user` for app-user OAuth authorization-code grants.
- `:service_account` for server-owned service accounts.
- `:domain_delegated_service_account` for Workspace domain-wide delegation.

Every Drive action and trigger advertises these profiles through the Jido
Connect action/trigger catalog. Service-account token minting lives in
`jido_connect_google`; Drive stays responsible for Drive-specific scopes and
endpoint behavior.

## Permission-Aware Field Projections

Google Drive `fields` expressions are provider-specific. `jido_connect` core
exposes action and catalog metadata so hosts can detect whether an action
supports `fields`, but it does not translate a universal embed-permissions
request across providers.

Use Drive-specific field presets when a host wants embedded permission metadata:

```elixir
alias Jido.Connect.Google.Drive.Fields

Fields.file_metadata()
Fields.file_with_permissions()
Fields.file_list_with_permissions()
Fields.permission_list()
Fields.revision_list()
Fields.comment_list()
Fields.reply_list()
Fields.shared_drive_list()
Fields.about_metadata()
```

For example, pass `Fields.file_list_with_permissions()` to
`google.drive.files.list` when you want Drive to return file metadata with
embedded permissions in one request. Use `google.drive.permissions.list` when you
prefer an explicit per-file permission request.

Hosts can discover support through action input metadata:

```elixir
{:ok, action} = Jido.Connect.action(Jido.Connect.Google.Drive, "google.drive.files.list")
fields = Enum.find(action.input, &(&1.name == :fields))

fields.metadata.presets.with_permissions
```

## Catalog Packs

- `:google_drive_readonly` includes account/quota metadata, file metadata reads,
  content reads, permission reads, revision reads, comment/reply reads,
  shared-drive reads, file-change polling, and file-change webhook metadata.
- `:google_drive_file_writer` adds common file metadata writes and folder
  creation. It intentionally excludes destructive delete, permission sharing,
  permission lifecycle mutations, revision lifecycle mutations, comment/reply
  mutations, and shared-drive administration.
- `:google_drive_watch` adds Drive push channel lifecycle actions for file and
  change notifications. It excludes file deletion, permission sharing,
  comment/reply mutation, and shared-drive administration.

```elixir
Jido.Connect.Catalog.search_tools("drive",
  modules: [Jido.Connect.Google.Drive],
  packs: Jido.Connect.Google.Drive.catalog_packs(),
  pack: :google_drive_file_writer
)
```

## Tool Availability

Generated plugin availability covers every Drive action and trigger, including
poll and webhook metadata. Hosts can pass a durable connection plus optional
allow lists to see `:available`, `:missing_scopes`, `:connection_required`, or
`:disabled_by_policy` per tool:

```elixir
Jido.Connect.Google.Drive.Plugin.tool_availability(%{
  connection: connection,
  allowed_actions: ["google.drive.files.list"],
  allowed_triggers: ["google.drive.file.changed"]
})
```

## Scopes

The connector prefers narrow Drive scopes:

- `drive.metadata.readonly` for metadata reads, permission listing, and change
  polling or push channel lifecycle.
- `drive.readonly` for file content export/download, comment/reply reads, and
  shared-drive reads.
- `drive.file` for app-managed file writes, deletes, permission lifecycle
  mutations, revision lifecycle mutations, and app-managed comment/reply
  mutations.
- `drive` for shared-drive administration such as create/update/delete,
  hide, and unhide.

## Streaming downloads and exports

For large files, hosts can opt into the provider's synchronous streaming client:

```elixir
alias Jido.Connect.Google.Drive.Client

result = Client.stream_download_file(%{file_id: file_id}, access_token,
  max_bytes: remaining_budget,
  collector: fn chunk -> IO.binwrite(destination, chunk) end
)
```

Use `stream_export_file/3` with `file_id` and `mime_type` for exports. The
collector returns `:ok` or `{:error, reason}` and runs before the next chunk is
read. The host owns the destination and must discard partial output after any
error or cancellation. Results contain the file ID, MIME type, status and bytes
received, not the body. Errors use `Jido.Connect.Error` and collector error
reasons are not exposed.

The stream delivers identity-encoded raw bytes, including JSON and CSV; it does
not apply the buffered API's body decoding or row normalization. The provider
requests identity encoding and rejects other encodings. The limit covers those
raw bytes, including when Content-Length is missing or inaccurate; a declared
length above the limit is rejected early. Pass `declared_size:` when Drive
metadata provides a size to reject it before opening a request. Retrying stops
once a chunk has been delivered. The original buffered APIs are unchanged. See
`Jido.Connect.Google.Drive.Client.Stream` for the full contract.
## Provider-neutral file storage

Drive offers the optional `file_storage.v1` actions beside its native file
actions. The [core authoring guide](../jido_connect/guides/authoring_connector.md#optional-file-storage-contract)
describes the discovery keys and shared request and response shapes.

- With no `parent_id`, `list_items` defaults to My Drive root children with
  shared drive support disabled. With `include_shared: true` and no parent,
  it enables shared drive support and lists accessible items in the user's
  Drive corpus, including shared-with-me and shared drive items, across
  folder levels. With a `parent_id`, the default lists only its direct
  children; `include_shared: true` also includes items shared with the caller,
  even outside that folder. Both nested modes enable Drive's shared drive flags.
  `trashed: false` (the default) lists only non-trashed items; `trashed: true`
  lists only trashed items. The trash and kind filters apply to the entire
  result, including items shared with the caller. A folder is
  classified by Drive's folder MIME type; shortcuts and other non-folder
  items have `kind: "file"`.
- `get_item` and `move_item` accept item IDs from either My Drive or shared
  drives. `get_item` reports the provider's trash status. `shared` is `nil`
  on shared drive items because Drive does not report that flag there.
- List and get use the advertised `default` or `with_permissions` field
  preset. Both expose any description, icon URL, and owner summaries
  already returned by that preset. Owner summaries contain only opaque ID,
  display name, email and avatar URL when available; move does not return
  owner summaries. If Drive omits embedded permissions, as it can for
  restricted items or items in shared drives, the result has `permissions: nil` even when
  requested. Drive user, group, domain and link ACLs are reported only as
  returned by Drive; the adapter does not infer extra grants or fetch each
  item's ACL separately. Drive content managers map to `editor`; organizers
  map to `manager`.
- `move_item` reads the item and destination before replacing parents in a
  single Drive update. A non-folder, trashed destination, or the item itself
  returns a validation error with reason `:invalid_destination_parent`. A
  lookup or update failure returns the normalized Google provider error
  (including its HTTP status, when received). Drive still decides whether
  a move is allowed, including moves involving shared drives. The action
  uses the native file update's `drive.file` (or `drive`) scope and
  `required_for_ai` confirmation metadata. Metadata-only grants cannot move
  items.
