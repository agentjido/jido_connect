# Host-Owned Storage

`jido_connect` intentionally does not ship Ecto schemas, migrations, storage
behaviours, or adapters.

Hosts own:

- durable connection records
- credential storage
- OAuth state/session persistence
- webhook delivery dedupe
- run and event audit history
- persona records and persona-to-connection bindings
- prepared-action approvals and atomic execution claims

The package contracts are `Jido.Connect.Connection`,
`Jido.Connect.ConnectionSelector`, `Jido.Connect.CredentialLease`,
`Jido.Connect.Run`, and `Jido.Connect.Event`.

`Run` and `Event` are shape contracts, not safe public maps. Their constructors
keep supplied `actor`, `payload`, and `metadata` values. The host must choose
the fields it needs and remove credentials, tokens, private provider data, and
other sensitive values before it stores, logs, or returns an audit record.
Do not serialize these structs directly to a public API. Keep raw request and
response data in a separate store with the host's own access rules if it is
needed for investigation. Core does not persist or redact audit history.

`CredentialLease` is the portable credential handoff between host-owned storage
and any generated action, sensor, or bridge call. Provider packages mint leases
from OAuth token exchanges, app installation token creation, API keys, or
host-configured bridge credentials; handlers read only from `lease.fields`.

## Connection Ownership

`Connection` records describe durable grants owned by a host principal:

- `owner_type: :user` for per-user OAuth credentials.
- `owner_type: :tenant` for tenant-wide shared installs, such as a Slack bot.
- `owner_type: :org` for organization-wide grants.
- `owner_type: :installation` for app installation grants, such as GitHub App
  installations.
- `owner_type: :system` for app-controlled credentials.

`jido_connect` validates resolved connections, profiles, scopes, and short-lived
leases. The connector DSL can declare policy requirements such as
`:repo_access` or `:workspace_access`, and generated projections expose those
requirements to host UIs, but the actual decision about whether an actor may use
a shared credential belongs to the host app.

Google and Microsoft user connection helpers derive their default ID from the
application `owner_id`. If one user links two accounts from the same provider,
the host must pass a different `id:` for each account and keep that ID stable
when it renews the connection. For example:

```elixir
{:ok, first} =
  Jido.Connect.Google.Connections.user_connection(
    %{"sub" => "google-account-1"},
    tenant_id: "tenant_1",
    owner_id: "user_1",
    id: "google:user_1:google-account-1"
  )

{:ok, second} =
  Jido.Connect.Google.Connections.user_connection(
    %{"sub" => "google-account-2"},
    tenant_id: "tenant_1",
    owner_id: "user_1",
    id: "google:user_1:google-account-2"
  )
```

The same rule applies to `Jido.Connect.Microsoft.Connections.user_connection/2`.
Use its account ID in the host-selected connection ID. Do not use an access
token or other secret as an ID.

## Host Policy

Set `policy: MyApp.Policy` on the Context to check actor-level access. A
host can also pass an explicit policy option for a call.

```elixir
policy = fn operation, params, context, connection ->
  if MyApp.Permissions.allowed?(context.actor, operation.id, connection) do
    :ok
  else
    {:deny, :not_allowed_for_connection}
  end
end

Jido.Connect.GitHub.Actions.ListIssues.run(params, %{
  integration_context: context,
  credential_lease: lease,
  policy: policy
})
```

Policies may be anonymous functions, modules exporting `authorize/4` or
`authorize/5`, or `{module, function}` tuples. The Context accepts a module.
An explicit policy takes precedence when it has a value. A missing or `nil`
policy option uses the Context policy. Denials return
`Jido.Connect.Error.AuthError` with `reason: :policy_denied`. Policy exceptions
are normalized into `Jido.Connect.Error.ExecutionError` instead of escaping as
raw exceptions.

Generated plugin availability accepts the same `policy` and `context` config.
Policy denial is reported as `:disabled_by_policy` so UIs can hide or disable
tools without exposing connection internals.

## Connection Selectors

Use `ConnectionSelector` when the caller knows which kind of credential should
be used but the host still needs to load the durable connection:

```elixir
{:ok, selector} =
  Jido.Connect.ConnectionSelector.tenant_default(:slack, "tenant_1",
    profile: :bot,
    required_scopes: ["chat:write"]
  )
```

Generated Jido Actions and Sensors can use a Context with a selector and a
host callback that receives the selector.

```elixir
context = Jido.Connect.Context.new!(%{
  tenant_id: "tenant_1",
  actor: %{id: "user_1", type: :user},
  connection_selector: selector,
  connection_resolver: {MyApp.Connections, :resolve},
  policy: MyApp.Policy,
  credential_resolver: MyApp.Credentials
})

Jido.Connect.Slack.Actions.PostMessage.run(params, context)
```

The connection resolver returns a `Jido.Connect.Connection`. An explicit
`connection_resolver` option takes precedence and can use a function or a
tuple with extra arguments. Core `invoke/4` and `poll/4` require a resolved
connection. The host issues the matching `CredentialLease` from its
credential store. `CredentialLease.from_connection/3` copies provider,
profile, tenant, owner, subject, and granted scopes from the connection.

Core then checks:

- the lease has not expired
- the connection id matches the lease
- the connection is connected
- the resolved connection matches the selector
- the connection profile is allowed for the operation
- the host policy allows this actor to use the connection
- the connection and effective lease scopes satisfy required scopes

If a lease carries its own scopes, the effective scopes are the intersection of
connection scopes and lease scopes. This lets hosts narrow a short-lived lease
without weakening the durable connection grant.

Direct Actions and polls accept a `Jido.Connect.CredentialResolver` module on
the Context or in trusted runtime options under `:credential_resolver`.
Connect selects the binding resolver, explicit resolver option, or Context
resolver, in that order. An omitted or `nil` option uses the Context value
for both `:credential_resolver` and `:policy`. If there is no resolver,
Connect requires a supplied lease.

Only a trusted host can select `credential_resolver: false` to skip the
Context resolver. Keep this option out of user input. The host must first
check any grants that the resolver would check. Connect still checks the
tenant, policy, lease binding, expiration, and scopes. If a resolver runs
and denies access, Connect never retries with a supplied lease.

Connect validates the operation input, connection tenant,
profile, policy, and connection scopes before it calls
`resolve_lease(context, operation_id, input)`.
The callback must check the current grant for the actor and requested resource
before it reads the secret. It returns `{:ok, %CredentialLease{}}` or
`{:error, %Jido.Connect.Error.AuthError{}}`. Connect checks the returned lease
before it calls the provider.

A durable turn can carry a grant reference. The resolver loads the grant and
checks current authority each time it runs. Keep tokens and leases out of
persisted turn context. A resolver denial ends the call, even when the caller
also supplied `:credential_lease`. Prepared actions use an explicit lease
because their approval snapshot binds the lease identity.

Plugin availability accepts the same selector/resolver pattern, so UIs can
show whether shared tenant or installation tools are available without exposing
raw credentials.

Persona selection stays outside Jido Connect. A host resolves the persona to an
exact connection and passes a stable `binding_ref` during both prepare and
commit. Jido Connect hashes that binding with the action, input, connection,
and public lease identity. Commit fails when the binding or other state changes.

## Prepared-Action Storage And Execution Claims

Store approved snapshots with `Jido.Connect.PreparedAction.dump/1` and restore
them with `load/1`. The versioned map is JSON-safe and secret-free. Keep the
original action input and encrypted credentials in separate host-owned stores.

A prepared action is not a one-use token. The core runtime is storage-free, so
it cannot know that a different process already committed the same snapshot.
The host must use a unique prepared-action ID to make one atomic execution
claim before it calls `commit/4`. A common state flow is `approved` to
`executing` to `succeeded` or `failed`. Only one process can change `approved`
to `executing`.

Do not clear an execution claim only because a worker timed out. The request can
have changed provider data before the worker lost the response. Store the
normalized delivery state and retry guidance with the claim. For
`:sent_outcome_unknown`, retry a mutation only when its action declares provider
idempotency and the handler sends the same provider idempotency key.

The `execution_id` and `idempotency_key` values are snapshot bindings and audit
data. Jido Connect compares them at commit and passes them to the handler. It
does not deduplicate them. The host owns uniqueness, claim recovery, retry
limits, and audit history.
