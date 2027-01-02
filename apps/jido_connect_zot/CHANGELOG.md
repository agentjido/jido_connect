# Changelog

## Unreleased

- Add an API-key credential lease profile that sends the username and API key
  as HTTP Basic credentials to an HTTPS registry origin.
- Add registry ping, paginated repository/tag browsing with an optional
  `next_last` cursor, and image inspection for manifests and multi-platform indexes
  that returns an allowlisted image config with environment values redacted.
- Add guarded streaming pushes from host-mapped, verified OCI image layouts,
  rejecting unapproved roots before reading content, bounding repeated
  descriptors, and publishing child manifests before tagging the root.
- Bind the registry origin to the connection through `metadata.base_url`.
  Requests fail before any HTTP call when the lease origin differs, so an
  approved push cannot be redirected to another registry.
- Remove embedded descriptor `data` from inspected manifests, and cap `platforms`
  at 1000 descriptors with a separate `platforms_truncated` count.
- Add read-only and upload catalog packs.
- Add five native Zot webhook triggers for repository creation, image updates,
  deletions, lint failures, and completed vulnerability scans.
- Verify Basic/Bearer HTTP sinks and normalize binary/structured CloudEvents with
  source binding, source/ID dedupe keys, and allowlisted, sanitized delivery data.
- Normalize provider errors with sanitized transport causes, `retry_after` hints,
  and delivery certainty so hosts can tell unsent requests from uncertain writes.

## 0.1.0

- Add the Zot OCI registry provider package scaffold for Jido Connect.
