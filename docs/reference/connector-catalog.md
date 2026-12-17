# Connector catalog and proposed V3 APIs

**17 December 2026** · [V2 source](https://github.com/agentjido/jido_connect/tree/0a318b368b1441834625c47f3a84a81710e50a81/apps) · [V3 source](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps)

Start with two reads. Let a file picker get item metadata from Drive or
OneDrive. Then let a schedule view get an event from Google or Microsoft.
Both pairs have available connectors. The second pair tests whether the
same method works outside storage. Keep all native actions available.

| Compatibility line | Registered connectors | With actions | Actions | Webhooks | Polls | Total entries |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| V2 · `0a318b36` | 38 | 36 | 551 | 59 | 11 | 621 |
| V3 · `d69c98f0` | 39 | 37 | 592 | 68 | 13 | 673 |

## Recommended order

These **11 groups** describe operations to test on V3. Start with the
first two groups. Keep the rest as candidates until two adapters can pass
the same tests. The names in the operation column are proposals.

| Priority | Group | First operation | Providers | What must stay distinct |
| ---: | --- | --- | --- | --- |
| 1 | File storage | `file_storage.v1/get_item` | Google Drive and OneDrive, then SharePoint and Nextcloud | Drive uses a file ID. OneDrive uses an item ID. SharePoint needs a drive ID and policy check. Nextcloud uses paths. Keep permissions optional. |
| 2 | Calendar | `calendar.v1/get_event` | Google Calendar and Microsoft Calendar | Map summary and subject to a title. Keep date-only events, zones, recurrence and cancellations. Require both calendar and event IDs. |
| 3 | Mail | `mail.v1/get_message_headers` | Gmail and Outlook | Return selected headers. Omit previews, bodies and attachments. Keep labels and folders separate. |
| 4 | Contacts | `contacts.v1/get_contact` | HubSpot and Salesforce, then Google Contacts | Start with ID and display name. Preserve field visibility, CRM associations and personal address book access. |
| 5 | Issues | `issues.v1/get_issue` | Jira and Linear | Map summary and title. Preserve native keys, statuses and project or team access. |
| 6 | Tasks | `tasks.v1/get_task` | Asana and Google Tasks, then Things and Trello | Include the Google task list. Preserve Things freshness. Archiving a card need not complete a task. |
| 7 | Code review | `code_review.v1/list_pull_requests` | GitHub and Bitbucket, then GitLab when actions exist | Resolve owner or workspace explicitly. Verify the last page. GitLab currently has no actions. |
| 8 | Scheduling | `scheduling.v1/list_event_types` | Cal.com and Calendly | Keep host and organization identity separate. A booking has a different lifecycle from a calendar event. |
| 9 | Pages | `pages.v1/get_page_summary` | Confluence and Notion, then Google Docs | Compare title and link. Keep rich text, revisions, truncation and edits native. |
| 10 | Customer support | `support.v1/get_case_summary` | Intercom and Zendesk | Compare conversation and ticket identity, subject and state. Protect internal notes and replies separately. |
| 11 | Records | `records.v1/get_record` | Airtable and SharePoint lists | Require container and record IDs. A Sheets range can move when someone inserts a row. Keep ranges separate. |

Implement the common operation in Connect core and the mappings in the
provider packages. See [agent bindings and examples](../guides/agent-service-bindings.md)
for a current Drive read and the proposed shared route. The
[service design](../adr/service-contracts.md) defines the result. The
[implementation plan](../plans/2026-12-17-service-contracts.md) gives the checks.

For each read, run the same host function twice with different bindings.
Test a missing item, denied access and omitted optional fields. Compare
both the result and what the provider received. Keep the scope and
classification of each native action. A provider may serve several groups.
SharePoint can supply library items for storage and list items for records.

### Keep these operations native

Keep analytics queries native until two providers agree on the metric,
unit and time window. Slack messages, X posts, Meet spaces, Forms surveys
and Slides presentations each need a second use case. Keep MCP and Webhook
as integration tools. Separate event delivery from business APIs. For
example, a Drive change checkpoint and a OneDrive delta token need tests
for replay and reset before they can share a change feed.

## Fix common behavior first

1. **Default values.** On V3, Zoi accepts `{}` for 66 actions across 23
   connectors where the catalog JSON Schema rejects it. For example,
   `jira.project.list` defaults `start_at` and `max_results`, yet JSON
   Schema requires both. Across 226 actions, the catalog requires 410
   fields marked optional with defaults. This larger count identifies
   fields for review. Only the 66 cases have a confirmed empty-input
   mismatch. A trial removed the optional defaulted keys from the root
   required list in memory. All 592 actions then agreed on `{}`.
   Fix the shared schema export and add a test for omitted
   defaults, explicit defaults, nulls and missing required inputs. Review
   changed schema fingerprints before enabling the correction.
2. **Result validation.** V3 OneDrive and SharePoint library reads failed
   at `:item`. Microsoft Calendar failed at `:event`. The handlers returned
   structs where the action schemas require maps. Drive and Google Calendar
   passed. See the [five routed checks](../plans/2026-12-17-service-contracts.md#current-system-and-measured-baseline).
3. **Pagination.** Of 140 V3 list actions, 48 use `page_size`, 29 use
   `limit` and 24 use `per_page`. Use `page_size` and an opaque
   `cursor` in new shared APIs. Bind the cursor to the query, account
   and provider. Return `items` and `next_cursor` for new contracts. Keep
   `page_token` and `next_page_token` for FileStorage v1. Drive can return
   `incomplete_search`. OneDrive returns `next_link` but its list action
   cannot resume it. Require a two-page test before offering a shared list.
4. **Writes and access.** V3 declares 297 reads, 184 writes, 57 external
   writes and 54 destructive actions. Test existing policies, client
   overrides and authorization on every path. Require confirmation before
   the first provider call when a new operation needs approval. Delay moves
   until two adapters can preserve parent and retry behavior. The current
   OneDrive update handler can only rename an item.

## All registered connectors

Counts show **actions / triggers**. A dash means the provider is absent.
The status is the V3 catalog value. The **Gaps** column counts confirmed
V3 empty-input mismatches. Each provider has one primary group for counting.
A provider can support multiple services. Links open the V3 source package.

| Group | Connector | Provider ID | V3 status | V2 | V3 | Gaps | Example V3 operation |
| --- | --- | --- | --- | ---: | ---: | ---: | --- |
| File storage | [Google Drive](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_drive) | `google_drive` | available | 47 / 4 | 44 / 4 | 4 | `google.drive.file.get` |
| File storage | [Microsoft OneDrive](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive) | `microsoft_onedrive` | available | 16 / 0 | 16 / 0 | 2 | `microsoft.onedrive.item.get` |
| File storage | [Microsoft SharePoint](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_sharepoint) | `microsoft_sharepoint` | available | — | 22 / 0 | 0 | `microsoft.sharepoint.library.item.get` |
| File storage | [Nextcloud](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_nextcloud) | `nextcloud` | experimental | 17 / 0 | 17 / 0 | 2 | `nextcloud.file.get` |
| Calendars | [Google Calendar](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_calendar) | `google_calendar` | available | 32 / 5 | 32 / 5 | 1 | `google.calendar.event.get` |
| Calendars | [Microsoft Calendar](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_calendar) | `microsoft_calendar` | available | 13 / 0 | 13 / 0 | 3 | `microsoft.calendar.event.get` |
| Mail | [Gmail](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_gmail) | `gmail` | available | 31 / 2 | 34 / 3 | 3 | `google.gmail.message.get` |
| Mail | [Microsoft Outlook Mail](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_outlook) | `microsoft_outlook` | available | 14 / 0 | 11 / 0 | 3 | `microsoft.outlook.message.get` |
| CRM contacts | [HubSpot](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_hubspot) | `hubspot` | experimental | 14 / 4 | 14 / 4 | 8 | `hubspot.contacts.contact.get` |
| CRM contacts | [Salesforce](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_salesforce) | `salesforce` | experimental | 15 / 0 | 15 / 0 | 4 | `salesforce.contacts.contact.get` |
| CRM contacts | [Google Contacts](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_contacts) | `google_contacts` | experimental | 22 / 1 | 22 / 1 | 4 | `google.contacts.person.get` |
| Issues | [Jira](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_jira) | `jira` | experimental | 29 / 2 | 30 / 2 | 4 | `jira.issue.get` |
| Issues | [Linear](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_linear) | `linear` | experimental | 11 / 2 | 11 / 2 | 2 | `linear.issue.get` |
| Tasks | [Asana](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_asana) | `asana` | experimental | 17 / 4 | 17 / 4 | 0 | `asana.task.get` |
| Tasks | [Google Tasks](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_tasks) | `google_tasks` | experimental | 12 / 1 | 12 / 1 | 0 | `google.tasks.task.get` |
| Tasks | [Things Cloud](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_things) | `things` | experimental | 19 / 0 | 19 / 0 | 1 | `things.todo.get` |
| Tasks | [Trello](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_trello) | `trello` | experimental | 23 / 0 | 23 / 0 | 3 | `trello.card.get` |
| Code review | [GitHub](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_github) | `github` | available | 35 / 3 | 45 / 4 | 3 | `github.pull_request.list` |
| Code review | [Bitbucket](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_bitbucket) | `bitbucket` | experimental | 1 / 0 | 1 / 0 | 0 | `bitbucket.pull_request.list` |
| Code review | [GitLab](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_gitlab) | `gitlab` | experimental | 0 / 0 | 0 / 0 | 0 | No catalog entries |
| Scheduling | [Cal.com](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_calcom) | `calcom` | experimental | 8 / 4 | 8 / 4 | 1 | `calcom.event_types.list` |
| Scheduling | [Calendly](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_calendly) | `calendly` | experimental | 10 / 2 | 10 / 2 | 3 | `calendly.event_types.list` |
| Pages | [Confluence](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_confluence) | `confluence` | experimental | 6 / 0 | 6 / 0 | 0 | `confluence.page.get` |
| Pages | [Notion](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_notion) | `notion` | experimental | 13 / 0 | 13 / 0 | 0 | `notion.page.get` |
| Pages | [Google Docs](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_docs) | `google_docs` | experimental | 3 / 0 | 3 / 0 | 0 | `google.docs.document.get` |
| Support | [Zendesk](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_zendesk) | `zendesk` | experimental | 9 / 2 | 9 / 2 | 0 | `zendesk.ticket.get` |
| Support | [Intercom](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_intercom) | `intercom` | experimental | 15 / 8 | 15 / 8 | 1 | `intercom.conversation.get` |
| Tables | [Airtable](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_airtable) | `airtable` | experimental | 11 / 0 | 11 / 0 | 0 | `airtable.records.get` |
| Tables | [Google Sheets](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_sheets) | `google_sheets` | available | 20 / 0 | 19 / 0 | 0 | `google.sheets.values.get` |
| Analytics | [Google Analytics](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_analytics) | `google_analytics` | experimental | 5 / 0 | 5 / 0 | 1 | `google.analytics.report.run` |
| Analytics | [Google Search Console](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_search_console) | `google_search_console` | experimental | 6 / 0 | 6 / 0 | 0 | `google.search_console.search_analytics.query` |
| Analytics | [PostHog](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_posthog) | `posthog` | experimental | 12 / 1 | 12 / 0 | 4 | `posthog.event.list` |
| Specialized tools | [Slack](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_slack) | `slack` | available | 40 / 23 | 41 / 32 | 6 | `slack.channel.list` |
| Specialized tools | [X](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_x) | `x` | experimental | 3 / 0 | 3 / 0 | 2 | `x.bookmark.list` |
| Specialized tools | [Google Meet](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_meet) | `google_meet` | experimental | 8 / 0 | 11 / 1 | 1 | `google.meet.space.get` |
| Specialized tools | [Google Forms](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_forms) | `google_forms` | experimental | 8 / 1 | 8 / 1 | 0 | `google.forms.form.get` |
| Specialized tools | [Google Slides](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_slides) | `google_slides` | experimental | 4 / 0 | 4 / 0 | 0 | `google.slides.presentation.get` |
| Integration tools | [MCP](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect) | `mcp` | experimental | 2 / 0 | 10 / 0 | 0 | `mcp.tools.list` |
| Integration tools | [Webhook](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_webhook) | `webhook` | available | 0 / 1 | 0 / 1 | 0 | `webhook.inbound.delivery` |

V3 marks 11 connectors available and 28 experimental. GitLab declares
authentication and webhook verification, with no actions or triggers.
Webhook only receives events. MCP moved from its own V2 app into V3 core.
The Google, Microsoft and Atlassian libraries supply shared code. Counting
umbrella apps would give 41 on V2 and 42 on V3.

## Differences between releases

The catalogs share 613 operation IDs. Of these, 23 have a different
top-level field definition. Five changed inputs only, 14 changed outputs
only and four changed both. For example, V3 adds `resource_key` to
`google.drive.file.get` and `incomplete_search` to the output of
`google.drive.files.list`. An equal field list cannot establish equal
behavior or equal nested data.

| Only on V2 | Operation IDs |
| --- | --- |
| Drive | `google.drive.storage.item.get`, `google.drive.storage.items.list`, `google.drive.storage.item.move` |
| Sheets | `google.sheets.range.format` |
| Outlook | `microsoft.outlook.draft.delete`, `microsoft.outlook.message.delete`, `microsoft.outlook.message.move` |
| PostHog | `posthog.log_alert.changed` |

V3 has 60 IDs absent from V2. SharePoint has 22, GitHub 11, Slack 10,
MCP 8, Gmail 4, Meet 4 and Jira 1. Check the intended behavior of each
V2-only operation before migrating a host. The merged V2 FileStorage
actions provide reference cases for V3.

## How to check the inventory

Run the [V3 diagnostic](../examples/service-contracts/README.md#interpret-the-diagnostic)
to reproduce the schema comparison and five native reads. To refresh the
inventory for both releases, follow these steps.

1. Compile each pinned release with its lockfile. Load the umbrella apps
   and call `Catalog.registered_modules/0` and
   `Catalog.discover_with_diagnostics/1`. Count every registration,
   including providers with no actions. Both runs returned no diagnostics.
2. On V2, enumerate `Catalog.tools/1` and describe each tool. On V3, use
   `Catalog.items_with_diagnostics/1`. Match each ID to one provider and
   compare the counts with its registration. For triggers use configuration
   and signal fields in place of action inputs and outputs.
3. Compare field names, types, required flags, defaults and enum values
   by name. For V3 actions, parse an empty map with the action's Zoi schema.
   Validate the same map with JSV for each action. The schema comparison
   exercises input validation only. The separate native reads use local
   HTTP fixtures.
