# Documentation inbox

**Current · Last reviewed 2026-12-31**

Use this log to track material that still needs review. Follow the
[documentation workflow](../AGENTS.md#documentation-workflow) and return
reviewed material to the [index](../README.md).

## Intake log

Use one row per item. Start with `new`, then use `reviewing`, `placed` or
`blocked`. Keep the row after placement. Record the final path and review
date in the result. For a blocked item, record who can resolve it and how.

| Intake date | Original path or source | Actual destination | Status | Result or next action |
| --- | --- | --- | --- | --- |
| 2026-12-31 | SDK upgrade to Zoi 0.20.1 | [V3 dependency record](../v3_status.md#dependency-record) | placed | 2026-12-31 · Verified the umbrella and demo locks, model catalog and tests. |
| 2026-12-17 | Maintainer request for a Plumbline 0.7 roadmap | [CV1](../plans/2026-12-17-connector-verification.md) | placed | 2026-12-17 · Draft checked against the Hex release and V3 source. T1 and T2 are ready for assignment. |

## Setup inventory

On 2026-12-17 the existing tree contained the index, 33 indexed documents
and three example scripts. No loose material required intake. All paths
below are relative to the repository root. For each retained item, the
source and destination were the same. This check covered placement and
links. It did not change any review or approval status.

### Fixed paths

| Source and destination | Reason to retain |
| --- | --- |
| [README](../../README.md), [contributing guide](../../CONTRIBUTING.md), [changelog](../../CHANGELOG.md), [license](../../LICENSE) and [usage rules](../../usage-rules.md) | Repository entry points and ExDoc inputs |
| [Repository instructions](../../AGENTS.md) and [documentation instructions](../AGENTS.md) | The directory determines which instructions apply. |
| [Authoring guide](../../apps/jido_connect/guides/authoring_connector.md) and the 17 pages under `docs/` listed in [mix.exs](../../mix.exs) | ExDoc reads the exact source paths. The index links to each guide. |
| [Core package](../../apps/jido_connect/README.md), [provider packages](../../apps/) and [demo](../../dev/demo/README.md) | Each package and the demo own their entry points. |
| [Roadmap](../../CONNECT_TODO.md) and [Google milestone](../../MILESTONE_2.md) | The root holds these project planning records. |
| [Meet event study](../research/google_meet_workspace_events_spike.md) | The [Meet connector](../../apps/jido_connect_google_meet/README.md) links to this study. |
| [V3 catalog](../reference/connector-catalog.md) and [service plan](../plans/2026-12-17-service-contracts.md) | The architecture and branch guides link to these source paths. |

### Other retained records

- [Decisions](../adr/) and [plans](../plans/) already record their status
  or prior review. The V3 service contract remains a proposal.
- [Agent bindings](../guides/agent-service-bindings.md) and the
  [example guide and scripts](../examples/service-contracts/README.md)
  form one tested set for a specific V3 commit.
- [Google studies and audits](../README.md#decisions-and-research) and the
  [May release review](../releases/2026-05-19-google-connectors.md) record
  earlier work. Check the target branch before using them as evidence of
  current behavior.
