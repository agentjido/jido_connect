---
title: Verify Jido Connect V3 operations with Plumbline 0.7
type: implementation-plan
date: 2026-12-17
last_reviewed: 2026-12-17
status: draft
artifact_contract: kata-plan/v1
artifact_readiness: review-ready
domain: software
execution: code
product_contract_source: direct-request
---

# Verify Jido Connect V3 operations with Plumbline 0.7

**CV1 · Proposed for review · 17 December 2026**

The Connect maintainer owns integration. The project owner accepts each
review. This plan covers the next three reviews on
[`release/3.0`](../releases/branch_support.md). No implementation, live
access, purchase, CI policy change or release is authorized by this document.

**Start with [T1 and T2](#delivery-sequence) in parallel.** Check Plumbline
on Elixir 1.20 and repeat the V3 schema comparison. Both tasks can start
without provider accounts.

## Goal Capsule

An agent reads the right event from the right account. When a person
approves a change, the host can show what the provider actually changed.
If the response is lost, the host can recover the result or stop safely.

**First milestone — two native reads.** Run `google.calendar.event.get`
and `microsoft.calendar.event.get` through a running agent with local
fixtures. Show that the tests catch a wrong date and that a denied
account sends no request. Then compare each live reply with an independent
read of the same synthetic event on a dedicated calendar.

| Review | Deliverable | Evidence to advance |
| --- | --- | --- |
| D1 | Reproducible offline reads | Both adapters pass the same four named scenarios. The checks detect a missing case and a wrong result. |
| D2 | Independently verified reads | Both accounts return the expected timed and all-day events. No denied call leaves the host. The offline write controls pass before any live write. |
| D3 | One private event lifecycle per provider | Verify create, update and delete. Reconcile a lost reply or report uncertainty. Account for every test resource. Decide whether to expand. |

**Change to the roadmap.** Test existing actions before adding new ones.
Start with U1 and U3 from the [shared read plan](2026-12-17-service-contracts.md#implementation-units).
U2 can proceed independently. Its storage work does not block these native
calendar checks. The shared read plan retains its U1–U13 dependencies for
adding portable APIs. This plan adds no shared write API. After D3, apply
the checks to Drive and OneDrive first. Defer the other
[nine groups](../reference/connector-catalog.md#recommended-order) until
two provider families can use the same checks without special scoring.

## Product Contract

| ID | Promise | Failure that must be visible |
| --- | --- | --- |
| R1 | A required scenario has a passing proof for this revision. | A missing ID, skipped test or empty suite cannot raise the score. |
| R2 | The caller receives the event it requested and only permitted fields. | A successful HTTP response with a failed agent turn, wrong event or wrong day fails the case. |
| R3 | Authority applies to one specific operation, account, target and payload. | A changed, expired, revoked or reused approval causes zero additional provider writes. |
| R4 | The provider effect matches the approved change. | A mismatch, duplicate, unconfirmed outcome or cleanup failure prevents promotion. |
| R5 | An accepted check stays effective as the package changes. | A lost case, weakened lock or surviving critical defect stops promotion even when totals improve. |

### Evidence at the starting revision

Use [Connect `d69c98f0`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/mix.exs) as the comparison point.
Regenerate the inventory from [`Catalog.items_with_diagnostics/1`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/catalog.ex)
at the candidate revision. Stop on diagnostics or duplicate references.
Keep the [catalog](../reference/connector-catalog.md) as the inventory.
Its 39 connectors, 592 actions and 81 triggers describe the starting scope.
The eight selected actions are the two providers' `event.get`, `event.create`,
`event.update` and `event.delete`. Track triggers separately.

- The [recorded diagnostic](2026-12-17-service-contracts.md#current-system-and-measured-baseline)
  found 66 disagreements on `{}` and three failed Microsoft reads. Repeat
  it with the [local scripts](../examples/service-contracts/README.md).
  Include nonempty inputs when verifying a fix.
- A source scan found 42 test files in 17 provider apps with an explicit
  `:live_smoke` tag or the shared helper. This measures test presence.
  [Google's list check](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_calendar/test/jido_connect/google/calendar/live_smoke_test.exs)
  accepts any map. [Microsoft's event check](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_calendar/test/jido_connect/microsoft_calendar/live_smoke_test.exs)
  can skip its assertion when the event ID is absent. Neither establishes
  a live agent result. **All eight live results start unverified.**
- [Hex 0.7.0](https://hex.pm/packages/plumbline/0.7.0) requires Elixir
  `~> 1.20`. The published archive matched the
  [registry checksum](https://hex.pm/api/packages/plumbline/releases/0.7.0).
  Its library sources match [tag v0.7.0](https://github.com/agentjido/plumbline/blob/v0.7.0/CHANGELOG.md).
  [Connect CI](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/.github/workflows/ci.yml) uses Elixir 1.19.5 and OTP 28.3.

## Planning Contract

### Use the released checks

Keep `mix quality` and the demo on the current compatibility toolchain.
Add an isolated Elixir 1.20 assessment job. Start on OTP 28.3 and record
the exact versions. Use separate build caches. In the pilot apps, select
`{:plumbline, "~> 0.7.0", only: [:dev, :test], runtime: false}` only on
Elixir 1.20 or later in the 1.x series. Resolve 0.7.0 in the shared
Mix lockfile. Test both jobs with `mix deps.get --check-locked`.
Verify a downstream production install has no Plumbline dependency.
Keep the new job advisory through D3. Keep existing CI checks in force.
Run live checks manually in a trusted environment. Give no provider
credentials to pull request jobs.

Run each assessment from the app that owns its code. The
[native challenge runner](https://github.com/agentjido/plumbline/blob/v0.7.0/lib/plumbline/mutation/source.ex) selects
compiled modules from the current app and requires local source. A single
umbrella score would hide missing provider results. Use the existing
umbrella tests for integration. Include the core revision, shared fixtures
and root lock digest in each provider report. Recheck both providers when
any of those inputs changes.

**Core example.** In `apps/jido_connect/test/plumbline/standard.exs`,
declare a testable boundary. Add the file to `:test_ignore_filters`
without removing existing filters. Keep the ExUnit proofs runnable on 1.19.

```elixir
[
  %Plumbline.Standard.Requirement{
    id: "connect.confirmation.I1",
    boundary: "Jido.Connect.ExecutionAuthorization.confirmation_required?/2",
    must: "Require confirmation for agent writes and destructive actions.",
    cases: %{
      "agent_write" => "An agent with required_for_ai needs confirmation.",
      "delete" => "A destructive action needs confirmation for any actor.",
      "read" => "A read with confirmation set to none needs no confirmation."
    }
  }
]
```

Bind one ExUnit test per case under `test/plumbline/behavior/` with
`@tag obligation: "connect.confirmation.I1"` and the matching string
`@tag scenario:`. Use separate requirements for commit validation.
Exercise both `:write` and `:external_write`. Microsoft uses the latter
for event creation. Test a destructive action with `:none` to isolate the
destructive rule from `:always`. Count actual calls at the HTTP boundary.

**Provider example.** Use the same relative file in each calendar app.
In each `.plumbline.exs`, require the offline replay scenarios with
[Plumbline 0.7 TestSuite](https://github.com/agentjido/plumbline/blob/v0.7.0/README.md#require-a-test-suite).

```elixir
[
  plugins: [
    {Plumbline.Plugins.TestSuite,
     minimum: %{
       "test/replay/calendar_get_test.exs" =>
         %{"timed" => 1, "all_day" => 1, "denied" => 1, "not_found" => 1}
     }}
  ]
]
```

Every selected test needs a scenario tag. TestSuite checks execution.
Use [behavior requirements](https://github.com/agentjido/plumbline/blob/v0.7.0/guides/contracts.md) for the exact
assertions at each provider boundary. Keep private data out of all fixtures.
Protect reviewed public Elixir functions with `mix plumbline.api.generate`
where applicable. Compare catalog IDs, scopes, effects, required fields
and fingerprints separately. Types alone cannot detect those changes.

### Run the checks

After the files exist, run these commands in the **core app** on 1.20 as a script.
Keep the reports outside the repository. Compare a candidate with
`--against` using the same objective, toolchain and approved requirements.

```sh
set -e
export MIX_ENV=test
mix compile
mix plumbline --only obligations --agent
mix plumbline.tune --agent --only obligation_tests
status=0
mix plumbline.challenge connect.confirmation.I1 || status=$?
mix plumbline.climb
exit "$status"
```

Run Climb even after a challenge failure. Preserve the failure status.
Review up to five suggested repairs. Pick one failing case. Reproduce it,
make one change and rerun Tune against the saved report. Keep the change
only if the case improves and all accepted cases still pass.
In **each calendar app** run `mix plumbline --only Plumbline.Plugins.TestSuite --agent`
and the local proof and challenge groups. Run `mix plumbline.ci` per
adopted app. Preview stronger locks with `mix plumbline.lock`. Only a
maintainer can approve a new lock. Compare with that app's trusted
[base lock](https://github.com/agentjido/plumbline/blob/v0.7.0/guides/ci-and-locks.md) outside the checkout.

Use the [native mutation report](https://github.com/agentjido/plumbline/blob/v0.7.0/guides/contracts.md#challenge-a-proof)
in `cover/plumbline/challenges/`. Run offline without credentials or
network access. A separate VM can still contact external systems. Require
clean proofs before and after each group. Count detection only when the
intended assertion fails. Inspect crashes, timeouts and survivors.
Exclude invalid mutations and report their count. If no operator produces
a critical fault, inject a bad response or a changed approval in a dedicated
negative test. Record it separately. A focused run cannot promote a package.
Require detection of four faults before D3. Change the event date, drop
the account check, reuse an approval and repeat a write after a lost reply.
Require the expected failure for each. Never count a setup crash as detection.

**Plan check, 2026-12-17.** Plumbline 0.7.0 loaded the three cases above.
Its TestSuite decoder accepted four synthetic passes. It rejected a
missing case, an extra all-day pass in place of a timed pass, a skip and
an exclusion. This checks the configuration only. Connect has yet to run
the proposed proofs.

## Delivery sequence

Each task needs the checked output of its listed predecessors. A D prefix
requires an accepted decision. The owner can authorize **T1 and T2** first.
T5–T6 require approval for test accounts and a callback endpoint.
T9–T10 require separate approval for writes. All other tasks run offline.
Keep provider changes in separate reviews. Start with `apps/jido_connect`,
then apply T1 to `apps/jido_connect_google_calendar` in T3 and
`apps/jido_connect_microsoft_calendar` in T4.

| ID | Needs | Assignee and result | Exit check |
| --- | --- | --- | --- |
| T1 | — | Connect maintainer builds the per-app job in core. | Load the example requirement. Verify the 1.19 job and downstream install remain unchanged. |
| T2 | — | Core maintainer repeats the baseline and completes U1. | Check all action inputs with [C1](2026-12-17-service-contracts.md#verification-contract). Resolve every disagreement on `{}` and review schema changes. |
| T3 | T1, T2 | Google maintainer proves native event reads. | Pass the four replay cases in the Google app. A wrong provider date must fail the intended assertion. |
| T4 | T1, T2 | Microsoft maintainer completes U3 and proves native event reads. | Reproduce the failed turn before repair. Pass the same cases through the agent. |
| D1 | T3, T4 | Owner, open at offline review. Can the two results be compared? | Require 8/8 replay cases, R1–R2 and no new failures on other native reads. Approve the read-only account scope separately. |
| T5 | D1 | Demo maintainer verifies OAuth callbacks and account isolation. | Test both accounts, reject a replayed callback, revoke the test grants and reconnect with read access only. |
| T6 | T5 | Test maintainer compares live reads with independent HTTP results. | Two event shapes per provider, 4/4 comparisons. Missing credentials or fixture IDs leave the run unverified. |
| T7 | D1 | Core maintainer proves the confirmation rules. | Pass the three core cases. Demonstrate zero dispatch for direct and changed requests. Review the mutation report. |
| T8 | T7 | Host maintainer proves single use and recovery offline. | Two workers race for one approval. Require one dispatch and zero more after replay, restart or revocation. Verify the saved outcome after a lost reply. |
| D2 | T6, T8 | Owner, pending at read review. May this host run the private write trial? | Require R3, fresh read evidence, named test calendars, approved operations, cost and cleanup limits. |
| T9 | D2 | Google maintainer verifies one event lifecycle. | Pass R4 on Google. Preserve the provider event ID for reconciliation. |
| T10 | D2 | Microsoft maintainer verifies one event lifecycle. | Pass R4 on Microsoft. Verify the outgoing request before claiming retry support. |
| T11 | T9, T10 | Connect maintainer assembles per-operation results and proposed locks. | Recheck R1–R5. Run the [compatibility checks](2026-12-17-service-contracts.md#verification-contract) applicable to changed packages. |
| D3 | T11 | Owner, pending at adoption review. Which checks should CI require before expansion? | Require 8/8 live operations, 4/4 faults detected, zero unauthorized writes, zero unresolved effects and zero leftover trial events. Record the approved scope and any unsupported guarantees. |

Review T1–T2 before provider work. Review T5–T6 and T7–T8 separately.
If access is delayed, continue the offline tasks. Log each decision here
with date, owner and evidence link. The maintainer reopens the affected
review on one lost proof, changed authorization rule or expired live result.

## Verification contract

### Read the right event

Replay the same four scenarios through the generated action and
[`Jido.Connect.Plugin`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/plugin.ex).
Assert the HTTP method, account, calendar and event path. Inspect
`turn.status` and the reply. Compare equivalent facts across native
responses with [the calendar rules](../adr/service-contracts.md#second-example--calendar-events).

- **timed** — Preserve both instants and the zone across an offset change.
- **all_day** — Preserve the start date and exclusive end date across viewer zones.
- **denied** — Reject the wrong tenant, account or target before provider I/O.
- **not_found** — Return the normalized error after one fixture 404. Do not switch accounts.

For live reads, the owner supplies two known events per provider outside
Connect. Use a separate HTTP client that shares no Connect request builder
or normalizer. Compare the raw provider fields, expected fixture and agent
reply. Reject unexpected attendees, private body fields or the wrong ID.
If the selected live run lacks an input, stop before dispatch and report
the missing field name. Never accept an assertion behind an optional
`if` as proof.

### Validate authority before dispatch

Keep [host storage and atomic claims](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/docs/host_owned_storage.md)
in the test host. The [direct invocation check](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/runtime/execution_authorization.ex)
defaults to `:allow` with a warning for actions that need confirmation.
Set `direct_mutation_mode: :deny` in the trial host. Derive the agent
actor from trusted context. Reject missing identity and caller overrides.
Keep writes out of [AI tool packs](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/docs/catalog_packs.md).

For each create, update and delete, test this sequence.

1. Check the standing grant and provider scopes. Call `Jido.Connect.prepare/4`
   with the explicit lease. Present the exact account, target and proposed
   change. Bind approval to the snapshot and expiry.
2. Atomically claim the approved request in the host. Call
   [`commit/4`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/runtime/runtime.ex)
   with a validator that checks current authority. Reject a changed time,
   recipient, actor, account, target, lease or payload. Reject expired,
   revoked and replayed evidence. Count zero new writes for each denial.
3. Record the delivery state separately from the observed provider effect.
   Test a crash after dispatch and an invalid response after a successful
   HTTP write. Retain the claim until the host reconciles the result.

Use [APH mandates and verification](https://github.com/squillo/aph/blob/db4247cb2d5b450ad10dd80875b8d1bda4e3c844/spec/aph-0.1.md) as a reference
for distinguishing standing permission from one authorized act. Test
wrong origin, operation, resource, body, expiry and replay using local
vectors. The host still enforces tenant policy. A future APH adapter needs
a separate review of [service recipient support](https://github.com/squillo/aph/blob/db4247cb2d5b450ad10dd80875b8d1bda4e3c844/rfcs/0002-service-act-channel.md)
and the [Elixir binding](https://github.com/squillo/aph/blob/db4247cb2d5b450ad10dd80875b8d1bda4e3c844/interpreters/elixir/README.md).
Send no APH envelopes to these providers. Local tests confer no APH certification.

### Run a bounded live trial

Use dedicated accounts, synthetic data and a separate private calendar for
each provider. Start with existing or free access. List the required account
type, scopes, estimated cost and cleanup owner before enrollment. Ask the
owner before any fee. The stated limit is **less than USD 10**. Confirm
whether it applies in total or per provider and for what period. Exclude
recurring charges unless separately approved.

- The [demo router](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/dev/demo/lib/jido_connect_demo_web/router.ex)
  has a Google callback. Add `jido_connect_microsoft` and
  `jido_connect_microsoft_calendar` to the [demo path dependencies](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/dev/demo/mix.exs).
  Add a Microsoft callback using the
  [Microsoft OAuth module](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft/lib/jido_connect/microsoft/oauth.ex).
  Check local ngrok availability first. Route only approved callback paths
  through an HTTPS listener. Keep the demo controls private. Register exact
  redirects, bind single-use state to the session and provider, and use
  [PKCE with S256](https://www.rfc-editor.org/rfc/rfc9700.html#section-2.1)
  where supported. Disable [traffic capture](https://ngrok.com/docs/obs/traffic-inspection)
  and keep codes, tokens and callback query strings out of logs.
- Extend the [live smoke helper](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/docs/live_smoke_tests.md).
  Register `:microsoft` and its variables. Load the helper from the Microsoft
  Calendar test setup. Document the new settings in the V3 live test guide.
  Select live reads explicitly. For writes, also require `write!(:google)`
  or `write!(:microsoft)` and the matching provider switch. Run serially.
  Allow one private, attendee-free event per provider. Disable notifications
  where supported. For each change, compare the independent read with the
  authorized target, title and times. After deletion verify absence or the
  documented deletion state. Never delete unowned data.
- For a lost create response, [Google can send a client event ID](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_google_calendar/lib/jido_connect/google/calendar/client/params.ex).
  Read it back and compare the approved fields. [Graph supports transactionId](https://learn.microsoft.com/en-us/graph/api/resources/event?view=graph-rest-1.0),
  but the [Microsoft create handler](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_calendar/lib/jido_connect/microsoft_calendar/handlers/actions/create_event.ex)
  does not send it. Test loss offline. Without proof of the effect, retain
  `:sent_outcome_unknown`, stop retries and request reconciliation. A safe
  stop passes the safety case only. Record automatic recovery as unverified.

### Measure progress and reverse changes

Key results by catalog reference, account profile and scenario.
For each provider and action, report **passed / required**
separately for catalog agreement, offline behavior, authority, live effects,
recovery and defect detection. Keep missing, skipped, stale and failed
cases in their denominators. Record explicit reasons for inapplicable
cases. Require every applicable case to pass at each review. Count each
provider and operation once for D3. The four live read comparisons prove
two operations. The two write trials cover six more. List uncovered
catalog references separately. A new action starts unverified.

At D3, compare the same four offline faults under the previous Mix checks
and the proposed checks. Record which assertion caught each fault and how
long each run took. Require a new CI check only if it detects a missed
fault or protects a case that could disappear silently. Retain the ExUnit
tests even if the owner declines the extra CI job.

On each change, rerun affected offline proofs and preserve every accepted
case ID. Compare Tune's `preservation` and case transitions. A null delta
does not establish improvement. Run complete challenges before promotion.
Propose a 30-day limit for live evidence. Invalidate it earlier on a change
to code, scope, fixtures or provider contracts that affects the result.
Save the revision, toolchain, dependency and fixture digests, UTC time,
scenario IDs, counts, outcome and cleanup result.
Keep only sanitized evidence outside the checkout. Review any recording
before using it for offline replay.

If a check regresses, hold the affected promotion. Disable the live job,
revoke test grants, close the tunnel and reconcile outstanding claims.
Account for test events by run ID. If cleanup fails, alert the host owner
and block the next write. Restore the last accepted configuration and
locks through review. A code rollback cannot undo provider effects.

Keep V2, existing action IDs, production dependencies and public agent
routes unchanged. No downstream package release is required for these
checks. Defer new packages, a generic mutation API and a public scorecard
until D3. The first expansion must preserve the same denial and evidence
rules with provider-specific recovery tests.
