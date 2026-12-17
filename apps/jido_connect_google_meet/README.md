# Jido Connect Google Meet

Google Meet provider package for Jido Connect.

This package depends on `jido_connect_google` for shared Google OAuth,
transport, scope, and account behavior. It keeps Meet-specific DSL, handlers,
schemas, normalized structs, and tests package-local as those surfaces are
added.

## Status

This scaffold declares the provider package, user OAuth profile, Meet scope
resolver, generated Jido plugin shell, and normalized Zoi-backed structs.
Trigger work is intentionally split into later Beadwork tasks.

## Normalized Structs

- `Jido.Connect.Google.Meet.Space`
- `Jido.Connect.Google.Meet.ConferenceRecord`
- `Jido.Connect.Google.Meet.Participant`
- `Jido.Connect.Google.Meet.Recording`
- `Jido.Connect.Google.Meet.Transcript`

## OAuth Scopes

The provider declares the shared Google identity scopes plus Meet product
scopes:

- `openid`
- `email`
- `profile`
- `https://www.googleapis.com/auth/meetings.space.readonly`
- `https://www.googleapis.com/auth/meetings.space.created`

## Tool Surface

- `google.meet.space.create`
- `google.meet.space.get`
- `google.meet.conference_record.list`
- `google.meet.conference_record.get`
- `google.meet.recording.list`
- `google.meet.recording.get`
- `google.meet.transcript.list`
- `google.meet.transcript.get`

No Meet triggers are exposed yet. The generated plugin and provider metadata
are present so later tasks can add action families without changing package
wiring.

Recording and transcript actions expose metadata only. They do not download
recording media, Google Docs transcript content, or transcript entry text.

## Workspace Events Spike

Meet trigger subscriptions should be backed by Google Workspace Events and
host-owned durable state. See the
[Meet event study](https://github.com/agentjido/jido_connect/blob/main/docs/research/google_meet_workspace_events_spike.md).

## Catalog Packs

- `:google_meet_reader` exposes metadata-first read actions for spaces,
  conference records, recordings, and transcripts.
- `:google_meet_scheduler` adds meeting-space creation to the reader surface.

Both packs are action-first and mark Workspace Events triggers as later work.
They do not expose trigger ids until subscription lifecycle and host-owned
durable state are implemented.

## Tool Availability

Generated plugin availability is available from the scaffold and will report
one entry per generated action or trigger as those tools are added:

```elixir
Jido.Connect.Google.Meet.Plugin.tool_availability(%{connection: connection})
```
