# MCP Client Bridge

Core `jido_connect` requires ArborMCP `2.0.0-rc.10` for the MCP client protocol
and transports.
The `release/3.0` branch is for maintainer development with Action v3.

| Generated action | Required capability scope | Extra input |
| --- | --- | --- |
| `mcp.tools.list` | `mcp:tools:list` | Optional `cursor` |
| `mcp.tool.call` | `mcp:tools:call` | `tool_name`, `arguments` |
| `mcp.resources.list` | `mcp:resources:list` | Optional `cursor` |
| `mcp.resource_templates.list` | `mcp:resources:list` | Optional `cursor` |
| `mcp.resource.read` | `mcp:resources:read` | `uri` |
| `mcp.prompts.list` | `mcp:prompts:list` | Optional `cursor` |
| `mcp.prompt.get` | `mcp:prompts:get` | `prompt_name`, optional `arguments` |
| `mcp.completion.complete` | `mcp:completion:complete` | `ref`, `argument` |
| `mcp.endpoint.ping` | `mcp:endpoint:inspect` | None |
| `mcp.endpoint.status` | `mcp:endpoint:inspect` | None |

All actions require `endpoint_id` and the `endpoint_access` policy. They accept
an optional `timeout` in milliseconds, from 1 to 120,000. Tool calls retain the
Connect approval flow. Resources, prompts, completion, ping, and status return
`%{endpoint_id: id, result: mcp_result}`. MCP result keys remain strings.
List results retain `nextCursor`; pass it as `cursor` to get the next page.
Tool lists return normalized `tools` and optional `next_cursor` instead.
Schema checks for typed tool calls search up to 101 pages and reject cursor loops.

Connect does not publish an MCP server or own a general endpoint pool.
The host owns client callbacks, durable connections, credentials, policy,
approval records, and audit records.

## Install

Check out `release/3.0`. In the host application's `mix.exs`, add the core app
as a path dependency. Adjust the path to match your checkout.

```elixir
{:jido_connect, path: "../jido_connect/apps/jido_connect"}
```

Run `mix deps.get` in the host application. Mix installs the exact ArborMCP
release candidate from the core app's dependency declaration.

The host owns durable connections, credential storage, policy decisions,
approval records, and audit records.

## Discover the Bridge

`Jido.Connect.Catalog.Item` is the canonical catalog projection:

```elixir
{:ok, list_item} =
  Jido.Connect.Catalog.lookup_item(
    "mcp:action:mcp.tools.list",
    modules: [Jido.Connect.MCP]
  )
```

The old tool catalog functions remain narrow compatibility adapters. The
v2-only `action_catalog/1` adapter was removed. New code must use catalog
items.

## Configure a Client

The public endpoint ID and the ArborMCP client reference are different values.
The endpoint ID is safe catalog and policy data. A process name or reference
is runtime data and must not contain a credential.

A host can supervise an ArborMCP client and put its reference in a short-lived
credential lease:

```elixir
connection =
  Jido.Connect.Connection.new!(%{
    id: "mcp-files-tenant-1",
    provider: :mcp,
    profile: :endpoint,
    tenant_id: "tenant-1",
    owner_type: :tenant,
    owner_id: "tenant-1",
    status: :connected,
    scopes: [
      "mcp:tools:list",
      "mcp:tools:call",
      "mcp:endpoint:files",
      "mcp:tool:read_text_file"
    ],
    metadata: %{mcp_endpoint_id: "files", connection_revision: 1}
  })

lease =
  Jido.Connect.CredentialLease.from_connection!(
    connection,
    %{mcp_client_ref: MyApp.FilesMCPClient},
    expires_at: DateTime.add(DateTime.utc_now(), 300, :second),
    metadata: %{credential_version: 1}
  )
```

Connect does not stop a host-owned client. The host keeps credentials in that
client process.

For a fixed local endpoint, the host can map a public endpoint ID to a
supervised client reference:

```elixir
config :jido_connect,
  mcp_clients: %{
    files: %{client_ref: MyApp.FilesMCPClient}
  }
```

If the lease has an `mcp_endpoint` definition, Connect starts one ArborMCP client
for that connection generation. It stops that client after the generation
drains. The endpoint type supports ArborMCP stdio, streamable HTTP, and BEAM-local
transports. This is connection-scoped ownership, not an endpoint pool.

## Apply Scopes and Policy

The bridge checks these scopes:

- `mcp:tools:list`
- `mcp:tools:call`
- `mcp:endpoint:<endpoint-id>`
- `mcp:tool:<tool-name>` for a tool call

All operations require the `:endpoint_access` policy. Pass a host policy with
`policy:` when you invoke, prepare, or commit an operation. A policy module
exports `authorize/5` or `authorize/4` (see `Jido.Connect.Policy`). Core
calls `authorize(operation, input, context, connection, policy_context)`.
`operation` is the `Jido.Connect.ActionSpec` or `TriggerSpec`, `context` is
the `Jido.Connect.Context`, and `policy_context` is the `:policy_context`
option, or `%{}`. `authorize/4` omits the last argument. A 4- or 5-arity
function also works, and so does a `{module, function}` tuple, which gets the
first four arguments. Return `:ok`, `true`, `:allow`, `:allowed`, or
`{:ok, value}` to allow access. Return `:deny`, `false`, `{:deny, reason}`, or
`{:error, reason}` to deny it with `:policy_denied`.

```elixir
defmodule MyApp.ConnectPolicy do
  def authorize(_operation, %{endpoint_id: "files"}, %{actor: %{type: :user}}, _connection),
    do: :ok

  def authorize(_operation, _input, _context, _connection), do: {:deny, :not_allowed}
end
```

## List Tools

Call the list operation through the normal Connect runtime:

```elixir
{:ok, result} =
  Jido.Connect.invoke(
    Jido.Connect.MCP,
    "mcp.tools.list",
    %{endpoint_id: "files"},
    context: context,
    credential_lease: lease,
    policy: MyApp.ConnectPolicy
  )
```

Each tool result has a `schema_hash`. Keep this hash with a reviewed tool
selection.

## Prepare and Call a Tool

`mcp.tool.call` has an external-write effect. An AI caller must use
`prepare/4` and `commit/4`. The host must store a durable, one-use approval
claim. Core validates that claim through the supplied authorization callback.

```elixir
input = %{
  endpoint_id: "files",
  tool_name: "read_text_file",
  arguments: %{"path" => "/data/report.txt"},
  expected_schema_hash: reviewed_schema_hash
}

{:ok, prepared} =
  Jido.Connect.prepare(Jido.Connect.MCP, "mcp.tool.call", input,
    context: context,
    credential_lease: lease,
    policy: MyApp.ConnectPolicy,
    execution_id: execution_id,
    idempotency_key: idempotency_key
  )

{:ok, result} =
  Jido.Connect.commit(Jido.Connect.MCP, prepared, input,
    context: context,
    credential_lease: lease,
    policy: MyApp.ConnectPolicy,
    execution_id: execution_id,
    idempotency_key: idempotency_key,
    execution_authorization: approval,
    authorization_validator: &MyApp.Approvals.validate/3
  )
```

Connect lists the tool again before the call. It rejects the call if
`expected_schema_hash` does not match the current input schema.

Connect also binds the first observed schema hash for each tool to the current
connection generation. Later calls in that generation reject a different hash,
even if a caller updates `expected_schema_hash`. A new review does not change
an existing generation. After the host reviews a changed schema, it must
advance the durable `connection_revision` or lease `credential_version`, call
`Jido.Connect.MCP.EndpointLeaseManager.fence/2` with both new version values,
and use the updated connection and a fresh lease for the next call. For example,
if the current values are both `1`, the host can set `connection_revision: 2`,
keep `credential_version: 1`, and call:

```elixir
:ok =
  Jido.Connect.MCP.EndpointLeaseManager.fence(connection,
    connection_revision: 2,
    credential_version: 1
  )
```

The next acquisition starts a new generation with empty schema bindings. The
host must review the new hash and prepare a new approval. Old prepared calls
and leases must not be reused.

The host must not retry a tool call after an unknown send result. Connect
returns a `Jido.Connect.Error.ProviderError` with reason
`:mcp_write_uncertain` and delivery state `:sent_outcome_unknown`. The host
must reconcile the remote state before it makes a new call.

## Move from `jido_mcp`

Use this migration map:

| Previous use | New owner or path |
| --- | --- |
| List tools or call a reviewed tool | Core `Jido.Connect.MCP` |
| Register an endpoint in a shared pool | A host-supervised client reference or a connection-scoped lease endpoint |
| Use reviewed Jido Actions | Generated Connect Action v3 modules |
| Use runtime dynamic proxy Actions | Reviewed `Catalog.Item` values, packs, and `call_item/3`; there is no runtime proxy replacement |
| Use MCP resources or prompts | Core Connect actions with endpoint and target scopes |
| Receive modern or legacy list-change and resource notifications | `Jido.Connect.MCP.Session` |
| Publish MCP servers or use direct protocol transports | ArborMCP |
| Run coding-agent process lifecycles | Jido Harness |

Core Connect provides the client operations and managed notification sessions
listed above. Direct MCP protocol work and server publication belong in Arbor.MCP.
No change to the `jido_mcp` package is required for this release candidate.


## Read Resources and Prompts

Use generated Actions with the same host context as tool calls:

```elixir
Jido.Connect.MCP.Actions.ReadResource.run(
  %{endpoint_id: "files", uri: "file:///report.txt"},
  %{integration_context: context, credential_lease: lease, policy: MyApp.MCPPolicy}
)

Jido.Connect.MCP.Actions.GetPrompt.run(
  %{endpoint_id: "files", prompt_name: "review", arguments: %{"text" => "Draft"}},
  %{integration_context: context, credential_lease: lease, policy: MyApp.MCPPolicy}
)
```

In addition to the capability scope, grant `mcp:endpoint:<id>` and
`mcp:resource:<uri>` or `mcp:prompt:<name>`. Wildcards are `mcp:endpoint:*`,
`mcp:resource:*`, and `mcp:prompt:*`. Completion requires a `ref/prompt` reference
with `name`, or a `ref/resource` reference with `uri`; the same target scope
applies. The `argument` map has string `name` and `value` fields. Remote
resource text and prompt messages are content, not host instructions.
The effective credential lease must also grant each required wildcard. A
wildcard on the durable connection does not extend a narrower lease.

## Notification Sessions

Use `Jido.Connect.MCP.Session` under the host supervisor. Each session has an
immutable filter and a managed endpoint lease. Static client configuration
alone is insufficient; pass the client reference through a credential lease.

```elixir
{:ok, session} = Jido.Connect.MCP.Session.start_link(
  "files",
  %{"resourcesListChanged" => true, "resourceSubscriptions" => ["file:///report.txt"]},
  context: context,
  credential_lease: lease,
  policy: MyApp.MCPPolicy,
  subscriber: self()
)

# Receive {:jido_connect, :mcp, session, method, sanitized_params}.
# After ArborMCP reconnects and reads fresh state, receive
# {:jido_connect, :mcp, session, :resync, sanitized_snapshot}.
# Reconnect status arrives as {:jido_connect, :mcp, session, :status, phase}.
Jido.Connect.MCP.Session.status(session)
Jido.Connect.MCP.Session.close(session)
```

Filters also support `toolsListChanged` and `promptsListChanged`. A session
requires `mcp:notifications:listen`, endpoint access, and the matching list or
resource-read scopes. This also authorizes the reads ArborMCP makes during
resynchronization. Filters accept at most 100 resource URIs. Start a new
session to change its filter.

ArborMCP rejects a modern server acknowledgment that adds notification
categories or resource URIs. It checks the acknowledgment before reconnect
resynchronization can read resources. Connect also keeps the original allowed
filter and checks each event and snapshot before delivery. Equal and narrower
acknowledgments remain usable.

Sessions use `Arbor.MCP.Client.listen/3` with MCP 2026-07-28 peers. With MCP
2024-11-05 through 2025-11-25 peers, they use the public ArborMCP legacy listener
API. Both paths keep the requested Connect filter authoritative. Legacy
resource URIs are subscribed on the server and released when the session ends.

Modern reconnects provide a resynchronization snapshot. Legacy reconnects
restore requested resource subscriptions without a snapshot and report the
session as active. If any requested URI cannot be restored, Connect reports a
failed status and closes the session so the host cannot mistake partial event
coverage for a healthy subscription.

A session stops when its subscriber or subscription stops, or when its lease
expires or is revoked. Lease checks run before event delivery and at 100 ms
intervals. Hosts must fence connections when credentials, scopes, or policy
change. Status reports `:active` or `:reconnecting`. A failed resynchronization open
sends the safe `:failed` status and closes the session. Monitor the session
process to detect closure. Connect releases the
lease and cancels the stream or listener; it does not stop a host-owned client.

## Connection and Host Callback Contract

`EndpointLeaseManager` owns Connect leases and generation changes. ArborMCP owns
handshake, capability negotiation, protocol errors, transports, and subscription
state. Connect-owned clients use bounded requests with automatic reconnect and
request retry disabled. Reopen them with a new connection generation. A host
that needs reconnect can supervise and configure its own ArborMCP client.

Use ArborMCP's public `Arbor.MCP.Client.Handler` callbacks for roots, sampling, elicitation,
request progress, and log messages. Set the handler in the host client or in
trusted endpoint `client_options`; declare only supported capabilities. The
host applies its own approval and data policy to these server-initiated
requests. Connect never supplies an automatic sampling or elicitation approval.
Server publication and task-extension workflows are outside this client scope.
