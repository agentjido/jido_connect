# Jido Connect PostHog

`jido_connect_posthog` is the PostHog analytics provider package for `jido_connect`.

It includes:

- `Jido.Connect.PostHog`, a Spark-authored provider that compiles into Jido tools
- PostHog event actions (list events, get event, capture event, batch capture events)
- PostHog person actions (list persons, get person)
- PostHog insight actions (list insights, get insight)
- PostHog query action (run HogQL queries)
- PostHog feature flag actions (evaluate flag, list flags, get flag)
- Webhook trigger for log alerts that fire or resolve
- Signed or secret-header webhook verification and v1/v2 log alert normalization in
  `Jido.Connect.PostHog.Webhook`
- Scope resolver in `Jido.Connect.PostHog.ScopeResolver`
- Catalog packs for scoped tool discovery (`:posthog_reader`, `:posthog_writer`)
- REST client helpers in `Jido.Connect.PostHog.Client`
- REST transport boundary in `Jido.Connect.PostHog.Client.Transport`
- Response normalization in `Jido.Connect.PostHog.Client.Normalizer`
- OAuth 2.0 helpers (PKCE, refresh, revoke, dynamic client registration) in
  `Jido.Connect.PostHog.OAuth`
- OAuth client metadata builder in `Jido.Connect.PostHog.ClientMetadata`
- Mix tasks `jido.connect.posthog.oauth.metadata` and
  `jido.connect.posthog.oauth.register`

The Spark DSL declaration lives in
`lib/jido_connect/posthog.ex`. Provider handlers live under
`lib/jido_connect/posthog/handlers/`.

## Status

This is an **experimental** scaffold. Additional trigger fragments and
normalized structs may be added in subsequent waves.

## Installation

```elixir
def deps do
  [
    {:jido_connect_posthog, "~> 0.8"}
  ]
end
```

## Auth Profiles

The provider supports two authentication profiles:

- **Project API key** (`:project_api_key`): PostHog project API key sent as a
  Bearer token. Suitable for read-only queries and event capture within a
  single project. This is the default profile.

- **Personal API key** (`:personal_api_key`): PostHog personal API key sent as
  a Bearer token. Grants access across projects and supports full scope
  coverage including feature flags and write operations. Recommended for
  server-to-server integrations and CI.

- **OAuth user** (`:oauth2_user`): OAuth 2.0 authorization code flow with
  mandatory PKCE, refresh, and revocation. Opt-in. Uses PostHog's real API
  scopes. See [OAuth](#oauth).

## OAuth

PostHog has no OAuth app registration UI. A client identifies itself in one of
two ways:

- **Client ID Metadata Document (CIMD)**: recommended for hosted, multi-tenant
  apps. `client_id` is the public HTTPS URL of a JSON document you serve. There
  is no client secret, and the same `client_id` works for PostHog US and EU.
- **Dynamic Client Registration (DCR)**: `client_id` and `client_secret` are
  issued by PostHog's `/oauth/register/` endpoint and sent as
  `client_secret_post`.

PKCE (`S256`) is mandatory in both modes.

### CIMD setup

1. Generate the document for your public URL:

   ```sh
   mix jido.connect.posthog.oauth.metadata --url https://app.example.com --name "Acme Agents"
   ```

2. Serve it at its own `client_id` URL
   (`/integrations/posthog/oauth/client-metadata.json`):

   ```elixir
   def show(conn, _params) do
     conn
     |> put_resp_header("cache-control", Jido.Connect.PostHog.ClientMetadata.cache_control())
     |> json(Jido.Connect.PostHog.ClientMetadata.build(MyAppWeb.Endpoint.url()))
   end
   ```

3. Set `POSTHOG_CLIENT_ID` to that URL and leave `POSTHOG_CLIENT_SECRET` unset.

4. Ask each user for their PostHog region (US or EU) before redirecting, and
   pass it as `region:` to every OAuth call. See [Regions](#regions).

### DCR setup

```sh
mix jido.connect.posthog.oauth.register --url https://app.example.com
```

This writes `.secrets/posthog-oauth.env` (mode `0600`) with
`POSTHOG_CLIENT_ID` and `POSTHOG_CLIENT_SECRET`. The secret is never printed.
Through the default router the client is registered in both PostHog Cloud
regions. Pass `--region us|eu` to register with one region, or `--base-url`
for self-hosted PostHog.

### Authorization flow

```elixir
alias Jido.Connect.PostHog.OAuth

# 1. Start: store `pkce.code_verifier` next to `state` in the session.
pkce = OAuth.pkce_pair()

# CIMD clients pass the user's region (:us or :eu) to every call.
# DCR clients may omit it and use the oauth.posthog.com router.
url =
  OAuth.authorize_url(
    redirect_uri: "https://app.example.com/integrations/posthog/oauth/callback",
    state: state,
    code_challenge: pkce.code_challenge,
    region: region
  )

# 2. Callback: exchange the code with the stored verifier and region.
{:ok, token} =
  OAuth.exchange_code(code,
    redirect_uri: "https://app.example.com/integrations/posthog/oauth/callback",
    code_verifier: code_verifier,
    region: region
  )

# token.region, token.base_url, token.scoped_teams come from PostHog.
# Persist token.refresh_token in host-owned credential storage.

# 3. Lease for actions (the refresh token is never placed in the lease).
{:ok, lease} = OAuth.credential_lease(token, %{tenant_id: tenant_id}, owner_id: user_id)

# 4. Later: refresh (PostHog rotates refresh tokens; store the new one) and revoke.
{:ok, token} = OAuth.refresh_token(refresh_token, region: token.region)
:ok = OAuth.revoke_token(token.access_token, region: token.region)
```

`client_id` and `client_secret` default to the `POSTHOG_CLIENT_ID` and
`POSTHOG_CLIENT_SECRET` environment variables. Passing a secret together with
a CIMD (`https://`) `client_id` raises, because CIMD clients authenticate with
PKCE only.

### Regions

PostHog Cloud runs separate authorization servers for US
(`https://us.posthog.com`) and EU (`https://eu.posthog.com`).

- **CIMD clients must pass `region: :us | :eu`** (or `base_url:` for
  self-hosted PostHog) to `authorize_url/1`, `exchange_code/2`,
  `refresh_token/2`, and `revoke_token/2`. Without it they raise
  `Jido.Connect.Error.ConfigError`. The `https://oauth.posthog.com` router
  remembers one region per `client_id` for CIMD clients, so a US user and an EU
  user authorizing at nearly the same moment could have a code exchange sent
  to the wrong region. Talking to the regional server directly avoids that
  race. Ask the user for their region before starting the flow, as PostHog's
  own clients do.
- **DCR clients** registered through the router default to
  `https://oauth.posthog.com`. It picks the user's region (from their PostHog
  session, or a region picker) and routes each authorization code to the
  region that issued it. They may also pass `:region` or `:base_url`.

Token responses include `posthog_region` and `posthog_base_url` (exposed as
`token.region` and `token.base_url`). The lease stores the base URL so actions
call the right API host. Store `token.region` to pass back when refreshing or
revoking.

### OAuth scope matrix

| Action ID | Required scope |
|---|---|
| `posthog.event.list` / `posthog.event.get` | `query:read` |
| `posthog.person.list` / `posthog.person.get` | `person:read` |
| `posthog.insight.list` / `posthog.insight.get` | `insight:read` |
| `posthog.query.run` | `query:read` |
| `posthog.feature_flag.list` / `posthog.feature_flag.get` | `feature_flag:read` |

Default scopes: `query:read person:read insight:read feature_flag:read
project:read`. Optional scope: `feature_flag:write`. Scopes never widen on
refresh. To request more, start a new authorization.

`posthog.event.capture`, `posthog.event.batch_capture`, and
`posthog.feature_flag.evaluate` call PostHog's public ingestion endpoints,
which take a project API key rather than an OAuth token. They are not
available for `:oauth2_user` connections and report `:connection_required`.

## Project selection

Project-scoped actions (events, persons, insights, query, feature flags) call
`/api/projects/<project_id>/...`. The project id comes from the credential
lease's `project_id` field. Without one, actions use PostHog's `@current`
alias, which means the token's current project.

- `OAuth.credential_lease/3` sets `project_id` from `opts[:project_id]`, or
  from the token's `scoped_teams` when the user granted access to exactly one
  project.
- API-key leases built by the host can include `project_id` in their fields
  next to `api_key`.

## Host Override

The transport boundary reads `posthog_api_base_url` from application env,
defaulting to `https://app.posthog.com`. Self-hosted PostHog deployments
override this at runtime or via config:

```elixir
config :jido_connect_posthog, posthog_api_base_url: "https://posthog.example.com"
```

## PostHog Scopes

| Scope | Description |
|---|---|
| `events:read` | Read captured events |
| `events:write` | Ingest events |
| `persons:read` | Read person profiles |
| `persons:write` | Update person profiles |
| `insights:read` | Read saved insights and run queries |
| `feature_flags:read` | Read and evaluate feature flags |
| `feature_flags:write` | Manage feature flags |

## Scope / Policy Matrix

| Action ID | Required Scopes | Risk | Available to Project API Key |
|---|---|---|---|
| `posthog.event.list` | `events:read` | read | yes |
| `posthog.event.get` | `events:read` | read | yes |
| `posthog.event.capture` | `events:write` | write | yes |
| `posthog.event.batch_capture` | `events:write` | write | yes |
| `posthog.person.list` | `persons:read` | read | yes |
| `posthog.person.get` | `persons:read` | read | yes |
| `posthog.insight.list` | `insights:read` | read | yes |
| `posthog.insight.get` | `insights:read` | read | yes |
| `posthog.query.run` | `insights:read` | read | yes |
| `posthog.feature_flag.evaluate` | `feature_flags:read` | read | no (personal API key only) |
| `posthog.feature_flag.list` | `feature_flags:read` | read | no (personal API key only) |
| `posthog.feature_flag.get` | `feature_flags:read` | read | no (personal API key only) |

> **Note:** Feature flag actions require the `:personal_api_key` profile because
> `feature_flags:read` is not included in the `:project_api_key` scope set.
> Event capture actions require `events:write`, which is available through
> the project API key but is not a default scope—connections must explicitly
> request it.

## Actions

### Event Actions

| Action ID | Verb | Risk | Description |
|---|---|---|---|
| `posthog.event.list` | list | read | List captured events |
| `posthog.event.get` | get | read | Fetch a single event by UUID |
| `posthog.event.capture` | create | write | Capture a single event |
| `posthog.event.batch_capture` | create | write | Capture a batch of events |

### Person Actions

| Action ID | Verb | Risk | Description |
|---|---|---|---|
| `posthog.person.list` | list | read | List persons |
| `posthog.person.get` | get | read | Fetch a person by distinct ID |

### Insight Actions

| Action ID | Verb | Risk | Description |
|---|---|---|---|
| `posthog.insight.list` | list | read | List saved insights |
| `posthog.insight.get` | get | read | Fetch a single insight by short ID |

### Query Actions

| Action ID | Verb | Risk | Description |
|---|---|---|---|
| `posthog.query.run` | create | read | Execute a HogQL query with optional date range |

### Feature Flag Actions

| Action ID | Verb | Risk | Description |
|---|---|---|---|
| `posthog.feature_flag.evaluate` | get | read | Evaluate a flag for a distinct ID |
| `posthog.feature_flag.list` | list | read | List feature flags in the project |
| `posthog.feature_flag.get` | get | read | Fetch a single feature flag by ID |

## Webhook Triggers

| Trigger ID | Kind | Description |
|---|---|---|
| `posthog.log_alert.changed` | webhook | A log alert fired, resolved, errored, or broke |

The trigger compiles into the `Jido.Connect.PostHog.Sensors.LogAlert` sensor.
It calls no PostHog API, so it requires no scopes.

### Webhook Verification

A PostHog webhook destination authenticates deliveries in one of three ways.
Pick the one the destination uses with `signature_format:`:

| `signature_format:` | Destination setting | Checks |
|---|---|---|
| `:standard_webhooks` (default) | Signing secret, "Standard Webhooks" | `webhook-id`, `webhook-timestamp`, and `webhook-signature` headers; one or more `v1,<base64 HMAC-SHA256>` signatures over `"<id>.<timestamp>.<raw body>"`; a timestamp within ±5 minutes of now (pass `now:` to pin the clock in tests) |
| `:hmac_sha256` | Signing secret, "HMAC-SHA256 of the body" | `X-Hub-Signature-256: sha256=<hex HMAC-SHA256 of the raw body>` |
| `{:header, name}` | Secret header only, no signing secret | the `name` header equals the secret exactly (constant-time) |

For Standard Webhooks, a `whsec_`-prefixed secret is base64-decoded into the
HMAC key and any other secret is used as raw bytes. The other formats use the
secret as entered. Each delivery is checked against the one configured
format; a missing or wrong credential is rejected. With `{:header, name}`,
the secret header is removed from the delivery's `headers`. The host stores the secret
and passes the raw request body, not a re-encoded one.

```elixir
case Jido.Connect.PostHog.Webhook.verify_delivery(raw_body, headers, secret,
       signature_format: :standard_webhooks,
       seen_delivery_ids: recent_ids
     ) do
  {:ok, %{duplicate?: true}} -> :ignore
  {:ok, %{normalized_signal: nil}} -> :unsupported_event
  {:ok, delivery} -> dispatch(delivery.normalized_signal)
  {:error, %Jido.Connect.Error.AuthError{}} -> :reject
end
```

The delivery id is the `webhook-id` header, which stays the same across
retries. Secret-header deliveries may carry no `webhook-id`; dedupe those on
the signal's `alert_id`, `state`, and `timestamp`. The `:hmac_sha256` format
signs no timestamp, so it has no replay window; rely on `webhook-id` dedupe.
Verification errors are `Jido.Connect.Error.AuthError` values with reasons
such as `:invalid_signature`, `:stale_timestamp`, `:missing_webhook_id`, and
`:missing_signing_secret`.

### Log Alert Payload Versions

The `X-PostHog-Webhook-Version` header names the payload version, and it is
kept in the delivery's `metadata.webhook_version`. Both versions normalize to
the same signal:

- **v2** (Alertmanager format, current default): one alert per request. The
  event is `logs_alert.<posthog_event_kind>`: `firing`, `resolved`,
  `errored`, or `broken`.
- **v1** (legacy, for projects with a log alert webhook before 2026-11-06):
  `type` is `logs_alert.firing` or `logs_alert.resolved` and the fields sit
  under `data`.

### Log Alert Signal Fields

| Field | v1 source | v2 source |
|---|---|---|
| `state` | `type` suffix | `labels.posthog_event_kind` |
| `alert_id` | `data.alert_id` | `labels.posthog_configuration_id` |
| `alert_name` | `data.alert_name` | `labels.alertname` |
| `alert_url` | `data.alert_url` | `generatorURL` |
| `logs_url`, `threshold_count`, `threshold_operator`, `window_minutes` | `data.*` | `nil` |
| `result_count` | `data.result_count` | `annotations.value` as an integer |
| `service_names`, `severity_levels` (always lists) | `data.*` | `labels.service_name`, `labels.severity_text` |
| `timestamp` | `timestamp` | `startsAt`, or `endsAt` once resolved |
| `fingerprint`, `summary`, `description`, `error` | `nil` | `fingerprint`, `annotations.*` |
| `delivery` | `provider`, `event`, `id`, `duplicate?`, `received_at` | same |

Missing alert fields are `nil`. Other event types and alert sources still
verify, but carry no normalized signal; `normalize_signal/2` returns
`reason: :unsupported_event` for them.

## Catalog Packs

The provider ships with curated catalog packs for scoped tool discovery:

| Pack | Risk | Tools |
|---|---|---|
| `:posthog_reader` | read | Event, person, insight, query, and feature flag reads |
| `:posthog_writer` | write | Event capture and batch capture |

Use packs to restrict which tools are visible to a given surface:

```elixir
# Only expose read tools (analytics reader)
Catalog.search_tools("posthog",
  modules: [Jido.Connect.PostHog],
  packs: Jido.Connect.PostHog.catalog_packs(),
  pack: :posthog_reader
)

# Only expose event capture tools (event writer)
Catalog.search_tools("posthog",
  modules: [Jido.Connect.PostHog],
  packs: Jido.Connect.PostHog.catalog_packs(),
  pack: :posthog_writer
)
```

### Combining Packs

For a surface that needs both read and write access, pass all packs without
a `:pack` filter and let the caller manage scope at the connection level:

```elixir
# Full access — scope is governed by the connection's granted scopes
Catalog.search_tools("posthog",
  modules: [Jido.Connect.PostHog],
  packs: Jido.Connect.PostHog.catalog_packs()
)
```

## API Boundaries

All PostHog API traffic uses REST through
`Jido.Connect.PostHog.Client.Transport`, which builds bearer
requests against the PostHog API endpoint.

## Live-Test Guidance

The offline test suite exercises provider metadata, auth profiles,
generated plugin surface, scope resolution, catalog packs, tool availability,
webhook verification and normalization, and action handlers through injected fake clients and does **not** call live
PostHog APIs.

### Environment Variables for Live Testing

```sh
export POSTHOG_API_KEY="your-api-key-here"
# Never commit these values to version control.
```

For feature flag access, use a personal API key:

```sh
export POSTHOG_PERSONAL_API_KEY="your-personal-api-key-here"
```

### Live API Testing

To verify actions against a real PostHog instance:

1. Create a PostHog project at `https://app.posthog.com` (or your self-hosted
   instance).
2. Generate a project API key from **Settings → Project API Keys**.
3. Generate a personal API key from **Settings → Personal API Keys** (required
   for feature flag actions).
4. Set the environment variables above.
5. Run the test suite with live credentials only in isolated, non-CI
   environments.

### Switching Mock / Live Clients

The connector reads the token at runtime through the credential lease
mechanism; no code changes are needed to switch between mock and live clients.

### Scope Verification

Use the scope resolver to verify required scopes for each action:

```elixir
# Check what scopes an action needs
Jido.Connect.PostHog.ScopeResolver.required_scopes(
  %{id: "posthog.event.capture"}, %{}, %{}
)
# => ["events:write"]
```

### Tool Availability

The plugin module reports tool availability based on connection state:

```elixir
# Without a connection — all tools report :connection_required
Jido.Connect.PostHog.Plugin.tool_availability()

# With a connection — tools report :available or :connection_required
# depending on granted scopes
Jido.Connect.PostHog.Plugin.tool_availability(%{connection: conn})
```

## Package Quality Gates

The PostHog package enforces these quality gates:

- **Formatting**: `mix format --check-formatted` must pass.
- **Compilation**: `mix compile --warnings-as-errors` must pass.
- **Test coverage**: `mix test --cover` must meet the 80% threshold configured
  in `mix.exs`.
- **Quality alias**: `mix quality` runs all three gates in sequence.

Run focused quality checks from the package root:

```sh
cd apps/jido_connect_posthog
mix quality
```

Or from the umbrella root:

```sh
mix test apps/jido_connect_posthog/test --no-deps-check
```
