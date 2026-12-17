# Authoring A Jido Connect Provider

Provider packages should stay thin. The core `jido_connect` package owns the
runtime contracts, generated Jido adapter behavior, auth/credential boundaries,
scope checks, availability checks, and common provider helper APIs.

## Shape

A provider package should follow this layout:

- `lib/jido_connect/<provider>/integration.ex`
- `lib/jido_connect/<provider>/oauth.ex`
- `lib/jido_connect/<provider>/client.ex`
- `lib/jido_connect/<provider>/webhook.ex`
- `lib/jido_connect/<provider>/scope_resolver.ex` when scopes depend on input
- `lib/jido_connect/<provider>/handlers/actions/*`
- `lib/jido_connect/<provider>/handlers/triggers/*`
- `test/jido_connect/<provider>/*_test.exs`

Start a scaffold with:

```sh
mix jido.connect.gen.provider google_sheets
```

## Rules

- Generated Jido modules must stay thin adapters.
- Provider handlers read credentials only from `CredentialLease.fields`.
- Raw credentials never go through plugin config or agent context.
- Actions and triggers declare all supported auth profiles in the DSL.
- Use a scope resolver when required scopes depend on action params.
- Normalize provider API failures into `Jido.Connect.Error.ProviderError`.
- Verify webhooks with pure functions and return normalized signal payloads.
- Keep durable connection storage and credential storage in the host app.

## Core Helpers

- `Jido.Connect.OAuth` builds common OAuth URLs and Req defaults.
- `Jido.Connect.Http` builds common bearer requests and provider errors.
- `Jido.Connect.Webhook` verifies HMAC signatures and decodes JSON payloads.
- `Jido.Connect.Polling` handles checkpoint params and latest checkpoints.
- `Jido.Connect.Catalog` derives host-facing catalog metadata from integration
  specs and generated projections.

## Optional File Storage Contract

File-storage providers can opt into `Jido.Connect.FileStorage` per action.
Set `resource(:file_storage)` and `metadata(FileStorage.metadata(operation))`
for `:list_items`, `:get_item`, or `:move_item`. Use the shared request fields
and output schemas while translating provider-specific behavior inside the
provider package. Advertise only the operations the provider implements.

Hosts can discover candidates with `Catalog.tools(resource: :file_storage,
type: :action)`, call `Catalog.describe_tool/2`, and select by
`descriptor.metadata.contract == "file_storage.v1"` and
`descriptor.metadata.operation` (`"list_items"`, `"get_item"`, or
`"move_item"`). Then use the resolved tool ID with `Catalog.call_tool/3` or its
generated Action. The provider name and spelling of the tool ID are not part
of discovery. Metadata keys serialize as `"contract"` and `"operation"`.

The v1 inputs and outputs are:

- **List** (`ListRequest`): optional `parent_id` (scopes the default listing to
  direct children; omitted uses the provider's default browse scope), `kind`
  (`"file"` or `"folder"`; omitted includes both), `page_size` (1–100, default
  25), `page_token`, `trashed` (`false` by default, lists only non-trashed
  items; `true` lists only trashed items), `include_shared` (default `false`;
  can broaden the listing with items shared with the connection), and
  `include_permissions` (default `false`). Returns a `Page` as
  `%{items: [item], next_page_token: cursor}`.
  Use the cursor byte-for-byte with the same filters and connection.
  Only `nil` means there is no next page. A page may be empty and still have
  a cursor. Omit optional string fields instead of supplying `null`.
- **Get** (`GetRequest`): `item_id` and optional `include_permissions`
  (default `false`). Returns `%{item: item}`.
- **Move** (`MoveRequest`): `item_id` and `destination_parent_id`. Replaces
  all parents with the destination folder and returns `%{item: item}`. A
  move to the sole current parent is a successful no-op. Move does not
  request ACLs.

An `Item` is a metadata object with `id`, `name`, `kind`, `parent_ids`,
`mime_type`, `web_url`, `icon_url`, `description`, `owners`, `size_bytes`,
`created_at`, `modified_at`, `shared`, `trashed`, and `permissions`. Item and
parent IDs are non-empty, opaque, connection-scoped strings. `parent_ids` is
`[]` when the provider reports no parents. Nullable metadata fields may be
unavailable; timestamps, when supplied, are RFC 3339.

`owners` is a list of provider-reported owner summaries with optional `id`,
`display_name`, `email`, and `avatar_url`. The owner ID, when present, is
opaque and provider-scoped. An empty list means no owners were reported.
These summaries are display metadata and do not establish effective access.

An ACL projection is a list of `Permission` objects with `id`,
`principal_type` (`user`, `group`, `domain`, `anyone`, `unknown`), `role`
(`owner`, `manager`, `editor`, `commenter`, `viewer`, `unknown`), `email`,
`domain`, `display_name`, `discoverable`, `deleted`, and `expires_at`.
`permissions: nil` means unrequested or unavailable, and `permissions: []`
means the provider explicitly returned an empty projection. The projection
does not attest to effective access, group membership, link possession, or
the identity of the host's actor. Providers continue to enforce their own
access rules, and hosts make their own actor authorization decisions.

