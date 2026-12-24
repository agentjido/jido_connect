# Common service contracts for Jido Connect V3

**Proposed for review · 17 December 2026**

[PR #151](https://github.com/agentjido/jido_connect/pull/151) merged into
V2 as submitted. Its `Jido.Connect.FileStorage` module and Drive actions
supply the reference behavior. The [connector catalog](../reference/connector-catalog.md)
identifies the first provider pairs. The
[implementation plan](../plans/2026-12-17-service-contracts.md) describes how to
test them before adopting a shared API on V3.

See the [runnable examples](../examples/service-contracts/README.md)
for the existing agent plugin and the proposed shared operations.

## Recommended first design

Use existing action metadata and the existing agent plugin for the pilot.
Define each shared operation once in Connect core. A provider opts in by
adding a generated action and a handler. Keep its native operations
available. The [agent examples](../guides/agent-service-bindings.md) show how to
select a provider and how the host supplies the account.

Four fixture providers handled the file and calendar signals through
`Jido.Connect.Plugin` on two temporary agent definitions. This confirms that the current binding mechanism
supports this design. The provider data still needs validation. Start with
a shared item schema and common tests. Defer the proposed `service` DSL
until a second group demonstrates repeated work that it can remove.

For example, a file picker needs a name, a kind and an ID. It should accept
the same result from Drive and OneDrive. A backup tool that needs a Google
resource key or a Microsoft delta link can still select the native action.
Adding a third storage provider should require no changes to the file picker.

Use `file_storage.v1/get_item` as the first comparison. Check listing and
moves independently. Use calendars to check that the method works for a
second service. Treat each V2 wire contract as a compatibility commitment.
The Connect major version and the wire contract version are independent.

## What belongs where

| Owner | Responsibility |
| --- | --- |
| `jido_connect` | Define versioned operations, field types, defaults, effects, error behavior and common tests. Compile declarations and check results. |
| Provider package | Use the existing DSL to declare operations, authentication profiles, scopes and policy requirements. Map provider data, pagination and errors in clients and handlers. |
| Host | Select the tenant, account, provider and allowed actions. Supply the live context, credential resolver and any required approval. Store durable state. |

Keep the [existing execution path](../reference/architecture.md#authorization-flow).
A fixed agent route selects a generated action. A dynamic host can select
one from a reviewed catalog. Both paths use the Connect runtime for
authorization and execution. The existing plugin checks the binding against
the provider manifest. Keep Jido core independent of service contracts.

## Pilot with existing action metadata

Start with the [V2 storage declaration](https://github.com/agentjido/jido_connect/blob/0a318b368b1441834625c47f3a84a81710e50a81/apps/jido_connect_google_drive/lib/jido_connect/google/drive/actions/file_storage.ex).
In V3, use the same action name `:storage_get_item` in both providers.
The module names differ because each provider has its own namespace.
Keep the integration ID and action ID unique. Within each new declaration
use these existing DSL fields.

```elixir
resource(:file_storage)
verb(:get)
metadata(%{contract: "file_storage.v1", operation: "get_item"})
```

Add the provider's access, handler and effect rules. Validate the result
against the shared item schema before returning the public map. Verify the
catalog schema and generated action with the same fixtures. A generic
`:map` field cannot validate nested keys. Keep incomplete adapters out of
reviewed packs until the schemas agree.

### Contract identity and examples

Give the two file actions the generated suffix `Actions.StorageGetItem`.
Give the two calendar actions the suffix `Actions.CalendarGetEvent`.
The [implementation plan](../plans/2026-12-17-service-contracts.md#target-system)
lists the four IDs. Match the input, result, effect and error behavior for each operation.
Keep the integration ID, action ID, scope resolver, native clients and
authorization checks specific to the provider.

For the pilot, store the reusable storage schemas in
`Jido.Connect.FileStorage` and the calendar schemas in
`Jido.Connect.Calendar` inside core. Follow the existing `contracts/`
layout. Use ordinary data and Zoi schemas. The host selects a generated
action through a binding. The provider maps the response to the core
schema and returns a public map. Keep the provider's typed structs inside
its package.

Use `Jido.Connect.Error` for invalid input, missing authorization, absent
resources and provider errors. Reject unsupported options with a validation
error whose reason is `:unsupported_feature` before making an HTTP request.
Keep the provider and status on upstream failures. Use
`Jido.Connect.Sanitizer` before emitting public error details or telemetry.
Return no successful reply for an invalid result.

## Optional compiler support after the pilot

If both pilots justify a DSL, add an operation definition such as
`Jido.Connect.Service.FileStorage.V1`. Reuse the pilot's schemas. Its
`operation/1` function returns the operation name, resource, verb, required
effect, data classification, input and output fields, and supported options.
Use Connect fields for the top level and reusable Zoi schemas for nested data.
Keep service modules free of provider dependencies.

Add one Spark declaration, `service/2`, inside an action. A provider can use
`service/3` to select optional features. This example shows a proposed Drive
fragment. The compiler supplies the fields, resource and verb.

```elixir
alias Jido.Connect.Service.FileStorage

action :storage_get_item do
  id("google.drive.storage.item.get")
  service(FileStorage.V1, :get_item, features: [:permissions])
  label("Get storage item")
  handler(Jido.Connect.Google.Drive.Handlers.Actions.StorageGetItem)
  data_classification(:personal_data)
  effect(:read)

  access do
    auth([:user, :service_account, :domain_delegated_service_account], default: :user)
    scopes(["https://www.googleapis.com/auth/drive.metadata.readonly"],
      resolver: Jido.Connect.Google.Drive.ScopeResolver
    )
  end
end
```

OneDrive can declare `service(FileStorage.V1, :get_item)` on its own new
action, with its own handler and `Files.Read` access rules. Use distinct local
action names because OneDrive already generates `Actions.GetItem` and
`Actions.ListItems`. Do not rename the existing modules.

Expand the declaration in `Dsl.Transformers.BuildSpec` before
`Dsl.OperationRules` checks the resource and verb. Pass the expanded action
to `Dsl.SpecBuilder` to build the usual `ActionSpec`. Reject unknown
operations, duplicate bindings within a provider, unsupported features and
conflicting field declarations. Reject weaker effects or confirmation rules.
Validate data classification against the allowed set for that operation.
Preserve provider policies, previews and scope resolvers. Keep native actions
on their current compilation path.

Generate the request constructor, runtime validation, JSON Schema and example
payloads from the same field definitions. A provider cannot replace a shared
field with its own schema overlay. A required field must be present. A default
applies when the caller omits a field. A nullable field may contain `nil`.
These are three separate rules. Supply `to_input/1` for typed requests. Omit
absent optional values and preserve `false`, zero, empty cursors and explicit
nulls where the contract permits them.

### Discovery

V2 supplies `contract` and `operation`. The example adds `features` to the
V3 catalog. Derive these values from the validated action declaration.
Use the V1 identifier only for an operation that preserves its V2 behavior.

```json
{
  "contract": "file_storage.v1",
  "operation": "get_item",
  "features": ["permissions"]
}
```

The pair `{contract, operation}` identifies the behavior. The provider and
action ID identify the implementation. Features describe the optional behavior
of this operation only. Sort feature names for stable serialization. Use
strings on the wire and a fixed vocabulary in code.

Use `ConnectorCapability` for provider summaries. Keep `resource` and `verb`
for browsing. Neither a resource match nor inherited integration metadata
proves that an action implements a contract. Derive the binding from the
action before the catalog merges metadata. Include it in the reviewed
fingerprint. Keep the schema digest specific to the schema pair.

### Host example

This optional lookup is for dynamic hosts. A fixed agent binding needs
only the generated action and a matching host context.

A host that installs both packages can approve these two
read actions in a V3 catalog pack. The example uses proposed action IDs.

```elixir
modules = [Jido.Connect.Google.Drive, Jido.Connect.MicrosoftOnedrive]

pack =
  Jido.Connect.Catalog.Pack.new!(%{
    id: :file_picker,
    allowed_tools: [
      {:google_drive, :action, "google.drive.storage.item.get"},
      {:microsoft_onedrive, :action, "microsoft.onedrive.storage.item.get"}
    ]
  })
```

The proposed `Catalog.resolve_service/4` is a pure lookup over the supplied
reviewed items. This V3 example shows one host function for both providers.
The host puts `modules`, `pack`, the selected integration, the context and
the lease in a binding map. The caller supplies the item ID from that account.

```elixir
def read_item(binding, item_id) do
  alias Jido.Connect.Catalog

  with {:ok, items} <- Catalog.reviewed_items(binding.modules, binding.pack),
       {:ok, item} <-
         Catalog.resolve_service(items, "file_storage.v1", "get_item",
           provider: binding.integration
         ) do
    Catalog.call_item(item.ref, %{item_id: item_id},
      modules: binding.modules,
      pack: binding.pack,
      context: binding.context,
      credential_lease: binding.lease,
      direct_mutation_mode: :deny
    )
  end
end
```

For a host that installs only one package, omit the other module and its
pack entry. A reference to an absent action fails pack validation.
For Drive, select `:google_drive`. For OneDrive, select
`:microsoft_onedrive`. A Google grant can serve several products. Its
`:google` family alone cannot select the Drive integration. Keep the selected
integration, allowed pack, tenant and connection together. Supply any host
policy callbacks required by the selected action.

Use an explicit, nonempty list of allowed actions for an agent. An empty
`allowed_tools` list currently imposes no limit. Resolve only actions in the
supplied set. On zero matches return `:unsupported_operation`. On several
matches return `:ambiguous_operation` with safe candidate references. Reject
an unavailable feature with `:unsupported_feature` before provider I/O.
Use `Jido.Connect.Error` for these failures. Preserve authorization failures
and provider errors separately. Never select another account after an error.

## First comparison · File storage

Compare against the [V2 request and response definitions](https://github.com/agentjido/jido_connect/blob/0a318b368b1441834625c47f3a84a81710e50a81/apps/jido_connect/guides/authoring_connector.md#optional-file-storage-contract).
The following cases describe the V2 reference behavior. A V3 adapter can
support a subset of operations. Do not silently drop an option, narrow a
query, or change a default under the same contract identifier.

| Operation | Request | Result and guarantee |
| --- | --- | --- |
| `get_item` | Required `item_id`. Optional `include_permissions` defaults to `false`. | `%{item: item}` for one visible file or folder. No content bytes. |
| `list_items` | Optional `parent_id`, `page_size` (1–100, default 25), `page_token`, `kind`, `trashed`, `include_shared` and `include_permissions`. All three flags default to `false`. | `%{items: items, next_page_token: token}`. Drive defaults to non-trashed children of the given folder or My Drive root. Shared results can extend beyond the folder. |
| `move_item` | Required `item_id` and `destination_parent_id`. | `%{item: item}` after replacing all parents with the selected folder on the same connection. An unchanged sole parent needs no write. |

Only `get_item` enters this pilot. Accept a nonblank `item_id` and
an optional boolean `include_permissions` that defaults to `false`. Reject
explicit nulls and unknown inputs. Drive supports an explicit permission
request. OneDrive rejects `true` until it can preserve the same distinction
between unavailable and empty permissions. Avoid an extra request when
the flag is absent or false. Keep the feature visible in action metadata.

The following validation, pagination and approval rules are proposals for
V3. Verify them against the V2 fixtures. Give incompatible behavior its own
contract version or a separate operation.

Use nonempty opaque strings for IDs, including each entry in `parent_ids`.
Scope them to a connection and storage space. Return `[]` when the provider
reports no parents. Do not assume the ID survives a path-based move. The
caller uses the ID in the result.

The two example payloads represent equivalent files in different accounts.
The host can display either result with the same code.

| Provider input to the adapter | Shared result |
| --- | --- |
| Drive file with `file_id: "g1"`, `name: "Notes"`, PDF MIME type and `parents: ["g0"]` | `%{item: %{id: "g1", name: "Notes", kind: "file", parent_ids: ["g0"], permissions: nil}}` |
| OneDrive item with `item_id: "m1"`, `name: "Notes"`, a file facet and parent reference to `"m0"` | `%{item: %{id: "m1", name: "Notes", kind: "file", parent_ids: ["m0"], permissions: nil}}` |

Require `id`, `name`, `kind`, `parent_ids` and `permissions` in this result.
Fail validation if a required name or kind cannot be determined. Optional
metadata can include MIME type, size in bytes, RFC 3339 timestamps, web URL,
description, icon URL, owner summaries, sharing status and trash status.
Do not copy raw provider maps or temporary download URLs into the result.

**Permissions.** With the `permissions` feature, a caller can request the
provider's reported grants. Use `nil` for an unrequested or unavailable list
and `[]` for an explicitly empty list. Preserve this distinction before
native normalization inserts defaults. Each entry has an ID, principal type
and role. Map unknown types and roles to `"unknown"`. The host cannot infer
effective access from these entries. Never request permissions during a move.

**Pagination.** Only `nil` ends a listing. Return an empty filtered page
with its cursor when more data exists. Keep cursors opaque. Bind each to the
account, operation, folder and filters. Keep provider URLs inside the adapter.
Reject invalid continuations. A delta checkpoint cannot serve as a page token.
Report incomplete searches explicitly. Compare `include_shared` with and
without a parent. Check that `trashed: true` selects only trashed items
in both modes. Keep a provider on its native listing if it cannot meet
the agreed behavior.

**Writes.** Authorize the request before provider I/O. Read the source and
destination during the approved execution. Reject a missing,
trashed, non-folder or self destination. Prepare the action and show a
sanitized preview before an agent can move an item. Use `Connect.prepare/4`
and `Connect.commit/4` with the same binding, input, context and lease.
Validate host approval and the current reviewed fingerprint before commit.
The host owns one-use approval records. An uncertain write requires
reconciliation before a retry.

## Second example · Calendar events

Use `calendar.v1/get_event` on both providers. Require nonblank
`calendar_id` and `event_id`. Reject other inputs. Select the requested
calendar explicitly. The result is a public `event` map. The agent
returns that map as its reply data.

| Field | Rule |
| --- | --- |
| `id`, `calendar_id` | Opaque IDs in the bound account. Preserve the requested calendar reference. Validate the returned event identity. |
| `title` | Map Google's `summary` or Microsoft's `subject`. Use null for an absent title. Preserve an empty string. |
| `kind`, `series_id` | Use `single`, `series` or `occurrence`. Require a parent series ID on an occurrence. Use null otherwise. |
| `cancelled` | Map explicit cancellation to true. A canceled event with no time data may omit the time fields. Never invent a meeting time. |
| `all_day` | For a scheduled event, use true with `start_date` and exclusive `end_date`, or false with `start_at`, `end_at` and `time_zone`. Never combine both forms. |

Use ISO dates for all-day events. Keep dates unchanged across viewer
time zones. Use RFC 3339 instants with offsets for timed events. Preserve
the source zone. If a provider supplies a local time without a usable
offset, request an unambiguous instant or reject the result. Recheck the
end boundary and daylight-saving transitions. Exclude bodies, attendee
lists, meeting URLs and raw provider metadata.

```json
{
  "event": {
    "id": "e7",
    "calendar_id": "c2",
    "title": "Office closed",
    "kind": "single",
    "series_id": null,
    "cancelled": false,
    "all_day": true,
    "start_date": "2027-01-01",
    "end_date": "2027-01-02"
  }
}
```

An adapter must distinguish a recurring series from an occurrence. Keep
recurrence editing, meeting responses and provider-specific conference data
native until two implementations agree on their effects.

## Compatibility

Treat new V3 abstractions as experimental during the pilot. Promote each
shared operation after two independent adapters pass the same conformance
suite. This test applies to V3 proposals only.
Allow new operations and optional features that preserve existing requests
and responses. A change to required fields, accepted values, defaults,
scope of results, effects or cursor meaning requires a new contract major
version. With strict schemas, an extra response field can also break callers.
Keep the old version selectable through migration. Never select a newer major
version automatically. Contract versions are independent of Connect releases.
