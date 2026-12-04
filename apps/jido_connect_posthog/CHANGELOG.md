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
- Project-scoped endpoints use the lease's `project_id`. Without one they keep
  Req's `:project_id` placeholder, so a host `path_params` setting still
  applies. PostHog's `@current` alias is never used.
- `OAuth.credential_lease/3` requires `:project_id` unless the grant covers
  exactly one project.
- OAuth connections holding `<object>:write` satisfy `<object>:read` tool and
  action scope checks, as PostHog's write scopes include read.
- `get_event`, `get_person`, and `get_feature_flag` handlers keep calling
  two-arity injected clients when the lease has no request options.
- Add the `posthog.log_alert.changed` webhook trigger and its generated
  `Jido.Connect.PostHog.Sensors.LogAlert` sensor for log alerts that fire,
  resolve, error, or break.
- Add `Jido.Connect.PostHog.Webhook` for destination verification with an
  explicit `signature_format:`: Standard Webhooks (default; `whsec_` secrets,
  rotated signatures, ±5-minute replay window), `X-Hub-Signature-256` hex
  HMAC, or a secret header. It normalizes v2 (Alertmanager) and legacy v1 log
  alert payloads into one signal. `verify_delivery/4` attaches the normalized
  signal and flags duplicate delivery ids.

## 0.1.0

- Add the PostHog provider package scaffold for Jido Connect.
