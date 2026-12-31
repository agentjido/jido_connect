# Jido Connect documentation

**Current · Index reviewed 2026-12-31**

[Documentation workflow](AGENTS.md#documentation-workflow) · [Project role](ROLE.md) · [Inbox and intake log](inbox/README.md)

Choose a [compatibility branch](releases/branch_support.md) first. Use
`v2.x` for Jido V2 applications. Use `main` for maintainer
work on V3. The branch name identifies the Jido version.

## Start here

| Task | Start with | Then read |
| --- | --- | --- |
| Run a connector | [Installation](../README.md#installation) | [Demo host](../dev/demo/README.md) |
| Choose a provider | [Connector catalog](reference/connector-catalog.md#all-registered-connectors) | [Differences between V2 and V3](reference/connector-catalog.md#differences-between-releases) |
| Call a tool from a host | [Find a tool](../README.md#discover-and-search-tools) | [Run it with a credential lease](../README.md#execute-a-tool-safely) |
| Use an agent on V2 | [Generated actions and sensors](guides/generated_jido_modules.md) | [Host responsibilities](../README.md#host-responsibilities) |
| Build a provider | [Package layout](../apps/jido_connect/guides/authoring_connector.md) | [Actions, triggers and policies](guides/authoring_integrations.md) |
| Check access and data ownership | [Authorization flow](reference/architecture.md#authorization-flow) | [Host storage responsibilities](reference/host_owned_storage.md) |
| Prepare a change | [Contributing](../CONTRIBUTING.md) | [Local checks](../CONTRIBUTING.md#local-checks) and [release checklist](releases/release_checklist.md) |

The [architecture](reference/architecture.md) explains how the [core package](../apps/jido_connect/README.md),
provider packages and host fit together. See the [provider packages](../apps/)
for individual setup and API details.

## Provider guides

| Provider | Guides and reference |
| --- | --- |
| GitHub | [Authentication](providers/github/github_auth.md) · [Webhooks](providers/github/github_webhooks.md) · [End-to-end demo plan](providers/github/github_end_to_end.md) |
| Google | [Connector conventions](providers/google/google_connector_conventions.md) · [Extension patterns](providers/google/google_extension_patterns.md) · [OAuth scopes](providers/google/google_scope_audit.md) · [Polling checkpoints](providers/google/google_polling_checkpoints.md) |
| Atlassian, Trello and X | [Action contracts and ID migration](providers/atlassian_trello_x_action_contracts.md) |
| Notion | [Scope matrix](providers/notion_scope_matrix.md) |
| Slack | [Authentication and webhooks](providers/slack_auth.md) |
| Zendesk | [Scope matrix](providers/zendesk_scope_matrix.md) |

## Shared services on V3

**Start with the [connector verification plan](plans/2026-12-17-connector-verification.md).**
Use Plumbline 0.7 to check Google and Microsoft Calendar reads. Verify
approval and recovery before testing writes on private calendars.

**Proposed for review.** The first two services are file storage and
calendars. An agent uses one `Jido.Connect.Plugin` and declares its
actions in named bindings. The host supplies an authorized account for
each binding.

1. [Compare the 11 proposed groups](reference/connector-catalog.md#recommended-order)
   and the native operations each provider can supply.
2. [Review the service contracts](adr/service-contracts.md) for common
   fields, provider responsibilities and error handling.
3. [Bind services to an agent](guides/agent-service-bindings.md) and
   [run the three local examples](examples/service-contracts/README.md)
   to compare native reads with the proposed agent interface.
4. [Follow the shared read plan](plans/2026-12-17-service-contracts.md#v3-implementation-sequence)
   for the first three fixes, provider work, acceptance checks and rollback.

## Decisions and research

The two accepted Google decisions cover the [client backend](adr/google-product-client-backend.md)
and [service accounts and domain-wide delegation](adr/service-account-domain-delegation.md).
Use the following records for context.

- **Design studies** · [Generated client evaluation](research/google_generated_client_spike.md) · [Meet Workspace events](research/google_meet_workspace_events_spike.md) · [Watch and checkpoint persistence](research/google_watch_checkpoint_persistence.md)
- **May 2026 snapshots** · [Google connector coverage](research/google_surface_audit.md) · [Provider gaps](research/google_provider_gap_audit.md) · [Release readiness review](releases/2026-05-19-google-connectors.md)

## Maintainer records

- [Zoi 0.20.1 and the temporary Jido override](v3_status.md#dependency-record)

- **V3 branch documents** · [Dependency status](https://github.com/agentjido/jido_connect/blob/main/docs/v3_status.md) · [Catalog packs](https://github.com/agentjido/jido_connect/blob/main/docs/catalog_packs.md) · [Live tests](https://github.com/agentjido/jido_connect/blob/main/docs/live_smoke_tests.md) · [Release candidate plan](https://github.com/agentjido/jido_connect/blob/main/docs/v3_release_plan.md)
- **November 2026 plans** · [Agent bindings and leases](plans/2026-11-23-1104-connect-agent-bindings-plan.md) · [Typed context](plans/2026-11-23-1258-typed-connect-context-plan.md) · [Upstream connector review](plans/2026-11-24-0710-harper-upstream-stack-plan.md)
- **Project records** · [Connector roadmap](../CONNECT_TODO.md) · [Google milestone](../MILESTONE_2.md) · [Usage rules](../usage-rules.md) · [Repository instructions](../AGENTS.md)
- **Fixed paths** · [Project README](../README.md) · [Changelog](../CHANGELOG.md) · [License](../LICENSE) · [Files kept in place and why](inbox/README.md#fixed-paths)

## Where to add a document

Put unreviewed material in the [inbox](inbox/README.md). For reviewed
work, use the [directory guide](AGENTS.md#structure). Link the document
from the relevant section above. For a public guide, add the path to
`extras` in [mix.exs](../mix.exs). Keep each guide filename unique.
ExDoc uses the filename for its page URL.
