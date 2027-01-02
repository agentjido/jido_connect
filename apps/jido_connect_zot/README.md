# Jido Connect Zot

Experimental Zot connector for the `v2.x` compatibility line (Jido v2).
Provides five typed Spark actions and generated Jido adapters:

| Action | Behavior |
| --- | --- |
| `zot.registry.ping` | Check the registry API with the connection credentials |
| `zot.repository.list` | Read a page of accessible repository names |
| `zot.tag.list` | Read a page of repository tags |
| `zot.image.inspect` | Read manifest/config or platform-index descriptors |
| `zot.image.push` | Stream a validated OCI image layout and publish a tag |

## Authentication

The initial and only profile is `:api_key` (kind `:api_key`). Zot expects the
username and API key as HTTP Basic credentials. The connector does not accept a
primary password field, perform browser login, acquire keys, or refresh them.

Enable keys alongside your existing authentication method in Zot:

```json
{"http": {"auth": {"apikey": true}}}
```

Merge this into the existing configuration, then reload/restart as appropriate.
Create an API key using an independently authenticated session (for example the
Zot UI). Capture it at creation and store it in your host's credential store.
Zot 2.1.24 prevents one API key from creating another. Use expiration and
repository restrictions where supported, and grant the identity the repository
permissions needed for reading and pushing. An admin credential is not required.

See [Zot API keys](https://zotregistry.dev/v2.1.22/developer-guide/api-user-guide/#using-api-keys).
A 404 from `/zot/auth/apikey` can mean API-key support is disabled or a proxy is
not forwarding that route. Registry ping alone does not prove a key can push.

Install from this checkout; packages are not yet published on Hex:

```elixir
{:jido_connect, path: "../jido_connect/apps/jido_connect"},
{:jido_connect_zot, path: "../jido_connect/apps/jido_connect_zot"}
```

## Host connection and lease

```elixir
alias Jido.Connect.{Connection, Context, CredentialLease}

connection = Connection.new!(%{
  id: "registry-1", provider: :zot, profile: :api_key,
  tenant_id: "tenant-1", owner_type: :system, owner_id: "build-service",
  status: :connected,
  metadata: %{base_url: "https://registry.example.com"}
})

lease = CredentialLease.from_connection!(connection, %{
  base_url: "https://registry.example.com",
  username: "build-robot",
  api_key: System.fetch_env!("ZOT_API_KEY")
}, expires_at: DateTime.add(DateTime.utc_now(), 300))

context = Context.new!(%{
  tenant_id: "tenant-1", actor: %{id: "builder", type: :agent},
  connection: connection,
  metadata: %{zot_sources: %{"build-123" => "/srv/builds/123/oci"}}
})

# Supply a real host policy that checks actor, connection, repository and source_ref.
policy = &MyHost.RegistryPolicy.authorize/4

Jido.Connect.invoke(Jido.Connect.Zot, "zot.tag.list",
  %{repository: "team/app", limit: 100},
  context: context, credential_lease: lease, policy: policy)
```

The connection's `metadata.base_url` names the registry. Every request checks
that the lease `base_url` has the same origin (scheme, host, and port) and fails
with `:registry_origin_mismatch` before any HTTP request otherwise. A connection
without it fails with `:registry_origin_unbound`. Connect hashes the connection
into a prepared action, so changing the bound origin between `prepare` and
`commit` returns `:prepared_action_stale`. Changing only the lease origin
returns `:registry_origin_mismatch`. An approved push cannot be redirected to
another registry.

All actions require a host policy. The connector declares no OAuth scopes;
Zot's repository access control remains authoritative. Never place credentials
in action input, connection metadata, source references, or catalog data.

The URL must be an HTTPS origin without userinfo, query, fragment, or path
prefix. TLS verification stays enabled. Host transport configuration can add a
private CA through Req's connection options:

```elixir
config :jido_connect_zot, :req_options,
  connect_options: [transport_opts: [cacertfile: "/etc/ssl/private-registry-ca.pem"]]
```

Keep this transport configuration host-controlled. Redirects and automatic
retries are disabled. The lease is checked before each request; plan its TTL for
the entire transfer. Expiration does not revoke the underlying key and cannot
cancel a request already in flight.

## Push an image

The source must be an OCI image-layout directory containing `oci-layout`,
`index.json`, and `blobs/sha256/*`. Docker schema-2 image manifests and indexes
inside an OCI layout are supported. Docker daemon images and `docker save`
archives must be exported/converted to an OCI layout first.

The host maps a stable `source_ref` to that directory in
`context.metadata.zot_sources`. Action callers cannot supply arbitrary paths.
Keep the directory and mapping immutable throughout preparation and execution.
Choose `source_tag` when the layout index has multiple descriptors.

```elixir
{:ok, graph} = Jido.Connect.Zot.OciLayout.load("/srv/builds/123/oci", nil)

input = %{
  repository: "team/app", tag: "v1",
  source_ref: "build-123", expected_digest: graph.root.digest
}
opts = [context: context, credential_lease: lease, policy: policy]

{:ok, prepared} = Jido.Connect.prepare(Jido.Connect.Zot, "zot.image.push", input, opts)

# Host persists approval and atomically claims prepared.id before commit.
# Validator must check evidence against the prepared action and actor.
Jido.Connect.commit(Jido.Connect.Zot, prepared, input,
  Keyword.merge(opts,
    execution_authorization: approval,
    authorization_validator: &MyHost.Approvals.validate/3))
```

`expected_digest` binds the approved input to the selected root manifest/index.
The client validates file sizes and SHA-256 digests for the complete content
graph before contacting Zot, skips existing blobs, streams missing blobs in
64 KiB chunks, publishes child manifests by digest, then publishes the root tag.
Manifest bytes are retained after verification so final tag publication uses the
verified content. Inspection output is sanitized and bounded before it is returned.
Metadata documents are limited to 4 MiB, nesting to 32 levels, and the graph to
4096 unique objects. Upload URLs are restricted to the same registry origin and
repository upload path. SHA-256 is the supported digest algorithm.

Push is an external write with confirmation required for AI actors. A completed
push returns repository, tag, digest, media type, and uploaded/skipped blob counts.
Failures can leave uploaded blobs or digest-addressed manifests; publication is
not transactional. No automatic retry or rollback is attempted. A lost response
from a write is reported with `:sent_outcome_unknown`; follow Connect's retry
rules and reconcile registry state before retrying. Abandoned upload sessions
are left to registry cleanup. No provider idempotency guarantee is declared.

Transport failures retain `reason: :request_error` and expose a structured
`details.cause`, for example `%{type: Req.TransportError, reason: :timeout}` or
`%{type: Req.TransportError, reason: :closed}`. The message includes the cause
code. HTTP rejection errors keep their status code. Raw exception messages and
opaque reason payloads are omitted because they can contain credentials or
request data. Refused connections and DNS failures are reported with
`delivery: :not_sent` and are safe to retry. Rejected responses include
`details.retry_after` when Zot sends a `Retry-After` header.

## Catalog and pagination

The package registers `Jido.Connect.Zot` for catalog discovery.
`Jido.Connect.Zot.catalog_packs/0` provides `:zot_readonly` and `:zot_upload` packs.

List actions accept `limit` (1–1000, default 100) and `last`. When a result
includes `next_last`, pass it as `last` for the next page; it is omitted on the
last page. A full final
page may produce a cursor followed by an empty page. Results reflect the
credential's Zot permissions.

Inspect accepts a tag or SHA-256 digest. It does not download layers or scan
images. The returned config is allowlisted: platform fields, `created`, `author`,
`rootfs`, history timestamps, and runtime `User`, `ExposedPorts`, `Entrypoint`,
`Cmd`, `WorkingDir`, `Labels`, `StopSignal`, and `Volumes`. `Env` keeps only
variable names (`NAME=[redacted]`); history commands and comments and the legacy
`container_config` are omitted because they often contain build secrets.
`Entrypoint`, `Cmd`, and `Labels` are returned as built. Embedded descriptor
`data` in the returned manifest (`config`, `subject`, `layers`, `manifests`) is
removed so the raw config is never exposed. `platforms` holds at most 1000 index
descriptors. When an index has more, `platforms_truncated` gives the number
omitted. Text longer than 4096 bytes is truncated at a UTF-8 character boundary.
No search extension, delete actions, management or trust actions are included
in this basic connector.

## Native webhook triggers

| Trigger | Native event suffix |
| --- | --- |
| `zot.repository.created` | `repository.created` |
| `zot.image.updated` | `image.updated` |
| `zot.image.deleted` | `image.deleted` |
| `zot.image.lint_failed` | `image.lint_failed` |
| `zot.image.scanned` | `image.scanned` |

These are metadata-only webhook sensors, following Connect's host-owned ingress
contract. The host receives requests, binds them to a tenant/connection,
authenticates them, applies its subscription/registry access policy, persists
and deduplicates deliveries, and emits the corresponding Jido signal. Calling a
generated sensor does not start an HTTP server or create a remote subscription.
The existing action packs remain unchanged; subscribe to triggers separately.

Enable Zot's events extension in your registry deployment configuration (using a
build that includes events), and configure an HTTP sink pointing at your host:

```json
{
  "extensions": {
    "events": {
      "enable": true,
      "source": "https://registry.example.com",
      "typePrefix": "com.example.registry",
      "sinks": [{
        "type": "http",
        "address": "https://connect.example.com/webhooks/zot/registry-1",
        "timeout": "10s",
        "credentials": {"token": "REPLACE_WITH_RECEIVER_SECRET"}
      }]
    }
  }
}
```

Merge this with the existing Zot configuration. Provision a separate receiver
secret in Zot and the host's credential store. For Basic sink authentication,
replace `credentials` with `username` and `password`; Zot gives Basic precedence
when a username is present. These are webhook receiver credentials and are not
the registry connection's username/API key. There is no webhook subscription
CRUD action. See [Zot events](https://zotregistry.dev/v2.1.24/articles/events/).

At the host ingress boundary:

```elixir
alias Jido.Connect.Zot.Webhook

# Read the original request body and headers using the host HTTP framework.
# Fetch this credential from the receiver store bound to the ingress route.
credentials = {:bearer, System.fetch_env!("ZOT_WEBHOOK_TOKEN")}
# Basic alternative: {:basic, receiver_username, receiver_password}

{:ok, delivery} = Webhook.verify_delivery(raw_body, Map.new(request_headers), credentials,
  source: "https://registry.example.com", type_prefix: "com.example.registry")

# Atomically claim {connection.id, delivery.metadata.dedupe_key} in host storage.
# If already claimed, acknowledge without dispatch. Apply host policy and route
# delivery.event to its subscription before emitting delivery.normalized_signal.
```

`source:` defaults to `zotregistry.dev` and `type_prefix:` to `zotregistry`.
Custom prefixes map to the same `zot.*` trigger IDs. A source mismatch is rejected;
source is routing metadata and does not replace authentication. Both binary HTTP
CloudEvents (`ce-*` headers with JSON data) and structured
`application/cloudevents+json` envelopes are accepted. Supply headers as a map.
JSON bodies are limited to 4 MiB. Malformed envelopes/data return
`Jido.Connect.Error`; errors never include raw JSON parse exceptions.

The signal contains `event`, `source`, `event_id`, `repository`, optional `time`,
`reference`, `digest`, `media_type`, `actor`, `request`, `summary`, and `delivery`
metadata. Scan summary keys retain Zot's camelCase names, such as
`criticalCount` and `maxSeverity`. Optional fields are omitted when absent.
Raw manifests, arbitrary extensions, and HTTP headers are not retained.
Authenticated unknown event types retain their CloudEvent type in delivery
metadata and have no normalized signal; acknowledge or quarantine them in the
host without dispatching.

Persist `delivery.metadata.dedupe_key`, which encodes CloudEvent source plus ID,
scoped to the host connection. `seen_delivery_ids: [key, ...]` can flag duplicates
when verifying, but does not replace an atomic host claim. Static Basic/Bearer
authentication provides no body signature or timestamp replay window; use HTTPS
and durable dedupe. The `signature_state: :verified` contract here means receiver
authentication passed. Trigger handlers normalize deliveries already verified by
the host and reject deliveries for other trigger types.

Zot must enable the relevant extensions to produce events. Scan notifications
require CVE scanning and describe successful scans that were not served from
cache. Lint notifications depend on lint failures. Sink delivery can fail;
use registry reconciliation for workflows that require complete state. No NATS
subscriber, host HTTP route, or remote registry configuration is installed by
this package.

## Verification

```sh
mix test apps/jido_connect_zot/test
mix quality
```

Tests use an HTTP boundary adapter and synthetic credentials. Live access needs
an enabled API-key endpoint and an explicitly provisioned test key; unit tests
never contact a registry.
