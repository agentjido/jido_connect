---
title: Shared file and calendar reads for Jido Connect V3
type: implementation-plan
date: 2026-12-17
last_reviewed: 2026-12-17
artifact_contract: kata-plan/v1
artifact_readiness: implementation-ready
domain: software
execution: code
product_contract_source: direct-request
---

# Shared file and calendar reads for Jido Connect V3

**Proposed for review** · Target `release/3.0` · Implementation has not started.

The [verification roadmap](2026-12-17-connector-verification.md) starts with
native Google and Microsoft Calendar actions and reuses U1 and U3 below.
Keep the order below for the two shared read APIs. The separate live
write trial does not add writes to these contracts.

## Goal Capsule

Give an agent one way to read a file and one way to read a calendar event.
A host can change the connector and account without changing the caller's
signal or reply handling. Start with **two operations, four adapters and one
existing agent plugin**. First repair the native actions that the pilot uses.

| Delivery | What the maintainer can verify |
| --- | --- |
| 1. Native reads | The same five reads commit through a running agent. The catalog and runtime agree on omitted defaults. |
| 2. File storage | The same file picker works with Drive and OneDrive. The caller changes only the account-scoped ID. |
| 3. Calendar | The same schedule view works with Google and Microsoft. A one-day event keeps its date. |
| 4. Adoption decision | Compare both implementations. Decide whether to repeat the pattern for mail and whether the compiler needs any changes. |

The [catalog](../reference/connector-catalog.md#recommended-order) ranks all 11 groups.
The [design](../adr/service-contracts.md) defines the contracts. The
[agent guide](../guides/agent-service-bindings.md) separates current examples from
proposed APIs. This plan defines implementation order and acceptance.

## Product Contract

### Actors and outcomes

A connector author declares a read and supplies the mapping. An agent author
selects a generated action on a named binding. A host chooses the provider,
tenant, connection and permitted target. The user receives only the agreed
metadata. The Connect maintainer accepts each delivery after reviewing its
checks. The owners below name implementation roles.

| ID | Requirement | Acceptance example |
| --- | --- | --- |
| R1 | Keep catalog and runtime inputs consistent. | Omit `supports_all_drives` in a valid Drive get. Both schemas accept the request. The handler sees the default `false`. Omit `file_id` and both reject it. |
| R2 | Preserve working native reads. | Each of the five native fixture calls below commits. The SharePoint call still requires access to the requested library. |
| R3 | Read a file or folder through either storage provider. | Given equivalent files in two accounts, one renderer consumes the same item fields. A folder stays a folder. No content bytes or temporary download URLs appear. |
| R4 | Read an event through either calendar provider. | A 1 January all-day event ends on 2 January, exclusively. A timed event preserves the instant and zone. A canceled occurrence cannot appear as an active series. |
| R5 | Keep access explicit. | A missing, ambiguous, mismatched or denied binding produces no provider request. A newly installed adapter cannot change an explicit pack's membership. |
| R6 | Make adoption reversible. | A host can restore the previous native routes and reviewed pack without rewriting accounts, grants, stored IDs or checkpoints. |

### Scope boundaries

All implementation belongs in `agentjido/jido_connect` on
[`release/3.0`](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143)
under the [branch policy](../releases/branch_support.md). The branch tracks Jido V3.
It does not set the Connect package version. Preserve the
[merged V2 reference](#v2-merge-record) and the V3 native actions.

The first delivery corrects input and output behavior. The new service
actions are additive and experimental. Keep existing IDs, signal routes,
provider policies and tool names. Count schema and fingerprint changes as
observable compatibility changes. Keep the nine remaining groups in the
catalog for later review.

Lists, moves, other writes, trigger unification, automatic provider choice,
a new service DSL, a provider-independent AI tool name and changes to
Jido core are outside this pilot. No deployment or publication is part of
the plan.

## Planning Contract

### Current system and measured baseline

[Reproduce the baseline and agent examples](../examples/service-contracts/README.md)
from this checkout. The diagnostic reports the existing failures. Use the
[verification contract](#verification-contract) to assess the fixes.

The baseline is [V3 `d69c98f0`](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps)
with the locked dependencies, Elixir 1.19.5 and OTP 28.3. The catalog has
39 providers, 592 actions and 81 triggers. Rebuild the baseline on the
implementation branch and record any drift before comparing changes.

**Input validation.** On all 592 actions, compare `Zoi.parse/2` of the
action input with JSV validation of the catalog schema. Use the same
empty object. In a temporary copy of each JSON Schema, remove a key from
the root `required` list only when the declared field is optional and has
a non-null default. Leave the field, default and other constraints intact.

| Empty input | Catalog at baseline | Temporary schema |
| --- | ---: | ---: |
| Both accept | 42 | 108 |
| Both reject | 484 | 484 |
| Runtime accepts and catalog rejects | 66 | 0 |
| Runtime rejects and catalog accepts | 0 | 0 |

The trial removed 410 required keys on 226 actions across 32 providers.
None of these actions had a root input overlay. The 66 confirmed differences
span 23 providers. This trial tested only `{}`. It gives no assurance about
valid nonempty requests, explicit nulls, nested values or real accounts.

**Agent execution.** Each call used a generated native action, an explicit
binding, a synthetic grant and an intercepted HTTP response. Each request
reached its fixture. A failed turn can arrive inside `{:ok, turn}`. Check
`turn.status` and the reply.

| Native action | Fixture | Observed turn | Required after delivery 1 |
| --- | --- | --- | --- |
| `google.drive.file.get` | File `a` | Committed | Preserve `file.file_id` and name. |
| `microsoft.onedrive.item.get` | File `a` | Failed at `:item` | Commit an item map with the file facet. |
| `microsoft.sharepoint.library.item.get` | Drive `d`, file `a` | Failed at `:item` | Commit an authorized item for the selected drive. |
| `google.calendar.event.get` | Calendar `c`, event `e` | Committed | Preserve the all-day dates and summary. |
| `microsoft.calendar.event.get` | Calendar `c`, event `e` | Failed at `:event` | Commit an event map with the subject and dates. |

All three failures occurred after successful HTTP responses. The output
schemas require maps. The handlers returned `DriveItem` or `Event` structs.
Converting the outer struct to a map made each fixture pass Zoi. Nested
values and permitted fields still require explicit review.

The existing core, five provider suites and examples reported zero
failures on this baseline, with 53 tests excluded. The three failures above came
from additional routed calls. Keep each reproducer as a regression test
that fails on the original code and passes after the repair.

**Plugin feasibility.** Two temporary agent definitions each selected a
storage provider and a calendar provider. All four fixture reads returned
the expected signal and reply through one plugin per agent. This verified
the binding and routing mechanism. Provider mapping, nested validation
and real accounts remain implementation checks.

### Target system

For a fixed route, the agent compiles the provider and selected action into
a binding. The host supplies the matching live context at each turn. A caller
sends only the operation input. The action calls the existing Connect
runtime. The provider maps its response and Connect validates it before
the agent returns the selected object. Keep agent state unchanged.

| Contract | Proposed signal and reply | Proposed provider action IDs |
| --- | --- | --- |
| `file_storage.v1/get_item` | `files.get` → `files.found` | `google.drive.storage.item.get`, `microsoft.onedrive.storage.item.get` |
| `calendar.v1/get_event` | `calendar.event.get` → `calendar.event.found` | `google.calendar.service.event.get`, `microsoft.calendar.service.event.get` |

All four IDs are new to the pinned V3 catalog. The Drive ID already exists
on V2. The action returns an envelope. The route selects `:item` or
`:event` for `reply.data`. Keep native routes separate. Never substitute
a different account or infer the provider from an opaque ID.

### Key technical decisions

| Decision | Reason and consequence |
| --- | --- |
| Keep shared contracts and conformance tests in `apps/jido_connect`. | Core owns schema generation and execution. Provider packages depend on core. Core tests use fixture providers so they never import a production adapter. |
| Extend the existing [schema builder](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/support/schema.ex) narrowly. | The [catalog builder](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/catalog/builder.ex) passes field declarations for action inputs. Correct defaults there. Support a reusable nested object schema for new outputs. Preserve explicit constraints and reject unknown fields. |
| Use existing action metadata and [one agent plugin](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/plugin.ex). | A plugin per service duplicates binding and lease selection. Two temporary providers already handled the same signal with the existing plugin. A new compiler feature needs evidence from both pilots. |
| Put end-to-end checks under [`examples/`](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/examples). | The [demo](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/dev/demo/mix.exs) currently includes only the Google half of these pairs. Exercise all four providers in the umbrella. Keep demo dependencies unchanged. |
| Keep discovery separate from authorization. | The [pack implementation](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/catalog/pack.ex) treats an empty allow-list as unrestricted. Use explicit nonempty references for agent packs. Compare existing filter-based packs before and after adding actions. The host must still authorize the target. |

## V3 implementation sequence

### Work graph

Start **U1, U2 and U3** independently after implementation is authorized.
The first review compares the corrected native reads with the pinned
baseline. The next reviews evaluate storage and calendars separately.

```text
U1 + U2 + U3             → Native read review
U4 → U5 → (U6 + U7) → U8 → Storage review
U9 → (U10 + U11) → U12   → Calendar review
U13                      → Adoption decision
```

Read the phases from top to bottom. A plus sign groups independent units. Each row is one reviewable local
change. Keep the regression tests with their fixes. Use synthetic accounts,
local responses and the repository lockfile. A separate decision covers
merging, enabling a host pack or releasing a package.

### Implementation units

| Unit | Owner and prerequisite | Change | Exit check |
| --- | --- | --- | --- |
| **U1** | Connect core · ready | Correct required keys in action input export. Use declared optionality and non-null defaults. Apply explicit schema overlays last. Add a catalog-wide comparison. | R1. Zero empty-object mismatches on the pinned 592. Every changed required key has a matching optional default. Review the schema and fingerprint diff. |
| **U2** | OneDrive · ready | Project the [item handler result](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/handlers/actions/get_item.ex) to a public map. Preserve the typed normalizer. Test [SharePoint's reuse](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_sharepoint/lib/jido_connect/microsoft_sharepoint/actions/document_libraries.ex) of this handler. | R2. Both native turns commit. A denied library fails before HTTP. Nested file and folder data serialize without provider structs or download links. |
| **U3** | Microsoft Calendar · ready | Project the [event handler result](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_calendar/lib/jido_connect/microsoft_calendar/handlers/actions/get_event.ex) to the declared public map. Keep the typed normalizer and current native field set. | R2. Native event reads commit for timed and date-only fixtures. Check the nested date values and exclude raw event bodies. |
| **U4** | Connect core · native review | Support the [V2 nested schema form](https://github.com/agentjido/jido_connect/blob/0a318b368b1441834625c47f3a84a81710e50a81/apps/jido_connect/lib/jido_connect/support/schema.ex) in V3. Validate the schema reference when compiling fields. Exercise runtime validation and catalog serialization with a fixture action. | R1, R3. A missing callback or malformed nested value fails. Required nullable keys round-trip. Existing schema pairs stay unchanged. |
| **U5** | Connect core · U4 | Define the [storage request and item](../adr/service-contracts.md#first-comparison--file-storage) under `apps/jido_connect/lib/jido_connect/contracts/`. Supply reusable request, reply and error vectors. | R3. The same examples pass the typed constructor, Zoi and JSON Schema. The V2 reference cases retain their meaning. |
| **U6** | Google Drive · U5 | Add `:storage_get_item` and its handler. Select metadata through the Drive client, honor the lease client override and request permissions only on demand. | R3. A file and a folder project correctly. Check the MIME type, parents and omitted versus empty permissions. |
| **U7** | OneDrive · U5 | Add `:storage_get_item` and its handler. Map file and folder facets and the parent reference. Omit permissions by default. | R3. Reuse U5 vectors. Reject an unknown kind. Reject an unsupported permissions request before HTTP. |
| **U8** | Example host · U6, U7 | Add a storage lesson under `examples/00_start_here/`. Run the same caller against two compiled agent definitions. Test reviewed catalog calls with exact references. | R3, R5. Check equivalent replies, unchanged state, denied access and the exact selected provider request. Review storage before U9. |
| **U9** | Connect core · storage review | Define the [event contract](../adr/service-contracts.md#second-example--calendar-events) and shared vectors. Require calendar and event IDs. | R4. Cover timed, all-day, canceled, series and occurrence examples. Reject unresolved instants and invalid date ranges. |
| **U10** | Google Calendar · U9 | Add `:calendar_get_event` and map summary, date values, status and recurrence identity. Honor the Google client override. | R4. Run U9 vectors through the action. Preserve a missing title and an empty title separately. |
| **U11** | Microsoft Calendar · U9 | Add `:calendar_get_event`. Always use the calendar-qualified path. Map subject, time zone, cancellation and series identity. | R4. Run U9 vectors. A missing calendar ID fails before HTTP. A zone without a reliable conversion cannot silently become UTC. |
| **U12** | Example host · U10, U11 | Run one schedule renderer against both agent definitions. Verify both reviewed catalog calls. | R4, R5. Equal fixtures render alike across a date boundary and a daylight-saving change. Replies omit bodies, attendees and meeting URLs. |
| **U13** | Connect maintainer · calendar review | Compare the generated surfaces and dependency floors. Document host adoption and reversal. Record the next-group decision. | R6. All checks below pass. Restoring the native configuration removes the shared tools from the host. |

For U6, U7, U10 and U11, keep the Spark declaration, handler and tests in
the provider package. Reuse the existing clients and normalizers. Run each
operation once through Connect authorization. Do not invoke one generated
action from another. Register each new ID with its scope resolver and compare
its access rules with the equivalent native read. In particular, the
[OneDrive](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/scope_resolver.ex)
and [Microsoft Calendar](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_calendar/lib/jido_connect/microsoft_calendar/scope_resolver.ex)
resolvers use lists of action IDs to recognize broader existing grants.
A direct check with the proposed IDs produced the differences below.
Preserve the native choice and test missing grants separately.

| Available grant | Resolver on the native ID | Resolver on the proposed ID before registration |
| --- | --- | --- |
| `Files.Read.All` | `Files.Read.All` | `Files.Read` |
| `Calendars.Read.Shared` | `Calendars.Read.Shared` | `Calendars.Read` |

Keep common test vectors with the core tests. Load them in the provider
test suites through test support only. Keep the generated modules thin.
Add catalog membership checks in the umbrella suite. A new action can
match an existing broad filter even when the pack configuration is unchanged.

### Verification contract

| Check | Inputs and expected evidence |
| --- | --- |
| **C1 · U1, U4** | For each changed schema, save the old and new required keys, digest and reviewed fingerprint at a fixed version. Check omitted and explicit defaults, `false`, zero, empty lists, nulls, unknown keys and missing required keys. Preserve enums, constraints and root overlays. Check generated actions as well as catalog calls. |
| **C2 · U2, U3** | Replay the five native reads above in an agent. Require five committed turns with matching IDs and serialized replies. Run the same responses through the handlers. Assert the failure location when a provider returns invalid data. |
| **C3 · U5–U12** | Use separate account IDs and compare normalized results after accounting for those IDs. Assert request method, path, selected fields and scopes. Test one provider installed, then both. A valid response produces exactly one reply. |
| **C4 · U8, U12** | Exercise missing and overlapping bindings, tenant mismatch, revoked grants, denied targets and insufficient scopes. Expect no provider request. A provider denial or rate limit preserves the normalized error and retry information. Keep credentials and private payloads out of telemetry. |
| **C5 · U8, U12, U13** | Diff catalog membership and exported tools. On the pinned baseline, expect 39 providers, 596 actions and 81 triggers after both pilots. Check 592 existing IDs, four additions and no trigger changes. An old reviewed tool with a changed fingerprint must fail before dispatch. |
| **C6 · U13** | Switch the host back to native routes and the prior explicit pack. Rebuild reviewed snapshots against the restored versions. Prove one original read per provider and confirm that shared actions are absent from that host's tools. |

Run these checks from the implementation checkout. The [umbrella aliases](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/mix.exs)
run example tests separately from `mix quality`. Run the [demo and CI checks](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/.github/workflows/ci.yml)
as a separate regression check.

```sh
set -e
mix deps.get --check-locked
mix test apps/jido_connect/test
mix test apps/jido_connect_google_drive/test apps/jido_connect_microsoft_onedrive/test apps/jido_connect_microsoft_sharepoint/test
mix test apps/jido_connect_google_calendar/test apps/jido_connect_microsoft_calendar/test
mix test.examples --warnings-as-errors
mix quality
(
  cd dev/demo || exit 1
  mix deps.get --check-locked
  mix format --check-formatted
  mix compile --warnings-as-errors
  mix test
)
```

Retain the connector factory check from CI when present. Save the pinned
commit, package versions, counts, failing case IDs, result of each command
and any excluded tests with each review. These are future acceptance checks.
The baseline above used synthetic responses only.

### Rollout and recovery

1. Review U1 independently. It can change 226 action input schemas.
   Update affected snapshots only after reviewing the field changes. Test
   stale snapshots before replacing them. Keep the native corrections
   independently reversible.
2. Validate each adapter outside the umbrella against its minimum supported
   dependencies. The four provider packages currently allow core `~> 0.8`
   for Hex builds. Set the minimum to the first core version that supplies
   the shared schema. Check the umbrella and demo locks. Test SharePoint
   against the corrected OneDrive version.
3. If publication is later approved, release core first, then any changed
   shared libraries, then providers. Release OneDrive before a SharePoint
   version that requires its fix. Deploy the host bindings last. Start with
   one test account per provider. Require explicit review of broad filters
   before enabling new reads. No new storage or data migration is required.
4. If an account mismatch, unexpected tool, sensitive field or invalid reply
   appears, disable that route and remove its explicit tool reference.
   Restore the previous host configuration and compatible provider versions
   before reverting core. Rebuild the reviewed pack for the restored versions.
   Never retry against a different account. Recheck C6.

### Decision after the pilot

The default is to retain action metadata and shared tests. Propose a
compiler extension only if both groups repeat a specific schema or access
rule that the existing declarations cannot enforce. Provide a failing
example and compare generated schemas, access rules and code size before
choosing it. Otherwise evaluate mail headers next. Record any operation
that must stay native and the field or access rule that prevented reuse.

### Definition of done

The Connect maintainer can reproduce C1–C6, inspect the four explicit
provider mappings, run both example lessons offline and reverse adoption.
Native checks, package constraints and pack membership have reviewed diffs.
No other service group or write operation enters the pilot.
The [catalog](../reference/connector-catalog.md#all-registered-connectors) remains
the inventory for both compatibility lines. Update it from the measured
catalog when the new actions land.

## Later operations

- **List items.** Test root, shared, trash, permission and folder filters.
  Preserve the cursor on an empty page. End only on null. Enforce page
  sizes from 1 through 100. Surface Drive's incomplete searches. The
  [OneDrive list action](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/actions/read.ex)
  returns a continuation link but cannot accept it. Verify a second page
  on both providers and reject links outside the expected Graph collection.
- **Move an item.** Keep this operation separate until two providers can
  preserve the name and return the destination item. OneDrive's
  [update handler](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/handlers/actions/update_item.ex)
  only renames items. Nextcloud moves paths. Require explicit approval,
  an unchanged-parent test, at most one write and reconciliation after an
  uncertain response. Check the default direct invocation path as well as
  strict mode. A warning alone cannot enforce approval.
- **Events.** Keep `TriggerSpec` and existing capability keys. Compare
  Drive checkpoints and OneDrive delta links for replay, duplicate delivery
  and reset behavior before defining a shared change feed.

## V2 merge record

[PR #151](https://github.com/agentjido/jido_connect/pull/151) merged into
`release/2.0` as submitted. The squash commit preserves Julien's authorship and applies the changes
once. Its files match the PR head. The fork history stays on the fork.

| Check | Verified result |
| --- | --- |
| Merge | [`0a318b36`](https://github.com/agentjido/jido_connect/commit/0a318b368b1441834625c47f3a84a81710e50a81) on `release/2.0` |
| Sole parent | `6a2b08cb7cf5eac04884dc1873f2ae67d2ea5c83` |
| Contributor | `jfayad` at `4b2b1de8d87b75438652b482697975a7b56085bb` |
| Net change | 25 files, 1,288 additions and 16 deletions in core, Drive and the Google surface audit |
| Git tree | `d23b23a1bb965304990971ec305ff04a54553ac8` |
| CI | [PR checks](https://github.com/agentjido/jido_connect/actions/runs/50055932305/job/154314031149) and [post-merge checks](https://github.com/agentjido/jido_connect/actions/runs/50063147485) passed for the umbrella, demo and connector factory. |

### V2 behavior to retain in the comparison

| Operation | V2 action | Behavior to record |
| --- | --- | --- |
| `list_items` | `google.drive.storage.items.list` | Default to root children. Preserve `include_shared`, `trashed`, `include_permissions`, `kind` and pagination. A shared listing can include items outside the folder. |
| `get_item` | `google.drive.storage.item.get` | Return one item. Distinguish unavailable permissions from an explicitly empty list. |
| `move_item` | `google.drive.storage.item.move` | Validate the destination, replace parents and skip the write if the sole parent already matches. |

The following findings apply to the merged V2 code.

* For AI moves, the direct call path defaults to a warning. A host that
  requires confirmation must deny direct mutations and use prepared execution.
* The three handlers use the HTTP client even if the lease supplies a
  `google_drive_client` override. Tests must intercept requests at transport level.
* The catalog marks some defaulted inputs as required. A list request struct
  can contain absent options as nulls that the runtime rejects. A parent ID
  in the returned list can be empty.
* Drive uses the user corpus. Shared-drive flags alone cannot guarantee a
  complete folder listing. See [Google's query modes](https://developers.google.com/workspace/drive/api/guides/enable-shareddrives).
