# Changelog

## Unreleased

- Add the opt-in `:oauth2_user` auth profile (OAuth 2.0 authorization code with
  mandatory PKCE, refresh, and revocation) using PostHog's real API scopes.
- Add `Jido.Connect.PostHog.OAuth` with CIMD (public client) and DCR
  (`client_secret_post`) client modes and credential leases that carry the
  regional API base URL. CIMD clients require an explicit `region: :us | :eu`
  (or `base_url:`); DCR clients default to the `https://oauth.posthog.com`
  router.
- Add `Jido.Connect.PostHog.ClientMetadata` for Client ID Metadata Documents
  and RFC 7591 registration requests.
- Add `mix jido.connect.posthog.oauth.metadata` and
  `mix jido.connect.posthog.oauth.register`.
- Read actions accept OAuth access tokens and call the lease's `base_url`.
- Fix project-scoped endpoints sending a literal `:project_id` path segment.
  Actions now use the lease's `project_id`, falling back to PostHog's
  `@current` project.
- Add the `posthog.log_alert.changed` webhook trigger and its generated
  `Jido.Connect.PostHog.Sensors.LogAlert` sensor for log alerts that fire or
  resolve.
- Add `Jido.Connect.PostHog.Webhook` for Standard Webhooks verification
  (`webhook-id`/`webhook-timestamp`/`webhook-signature`, `whsec_` secrets,
  rotated signatures, ±5-minute replay window) and log alert normalization.
  `verify_delivery/4` attaches the normalized signal and flags duplicate
  delivery ids.

## 0.1.0

- Add the PostHog provider package scaffold for Jido Connect.
