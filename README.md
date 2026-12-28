# Jido Connect

[![CI](https://github.com/agentjido/jido_connect/actions/workflows/ci.yml/badge.svg)](https://github.com/agentjido/jido_connect/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/agentjido/jido_connect/blob/main/LICENSE)
[![Ecosystem](https://img.shields.io/badge/ecosystem-jido.run-0ea5e9.svg)](https://jido.run/ecosystem)
[![Discord](https://img.shields.io/badge/discord-join-5865F2.svg?logo=discord&logoColor=white)](https://jido.run/discord)

Jido Connect is an integration framework for Elixir applications and AI agents
that call services such as GitHub, Slack, Google Workspace and Microsoft 365.
Each connector turns a service API into typed tools that check scopes, a
short-lived credential and your access policy before any request, while the
credentials stay in your application.

Jido Connect builds on Jido 3.0.0-beta.3, which it installs: call connectors
directly, or give them to Jido Agents as Actions.
[Documentation](https://github.com/agentjido/jido_connect/blob/main/docs/README.md) · [Jido ecosystem](https://jido.run/ecosystem)

> **Status:** Not yet published on Hex. `main` is the Jido v3 development line,
> for evaluation only: APIs can change between revisions without notice.
> Install from a pinned Git checkout as shown below. Applications on Jido 2
> should use the [`v2.x` branch](https://github.com/agentjido/jido_connect/tree/v2.x).

## Why Jido Connect?

Calling a service from an agent takes more than an HTTP request: OAuth and
tokens, input validation, a check that this actor may use this account,
approval before risky writes, and errors a program can act on. Hand-written
clients repeat that work per service and often hand raw tokens to the agent.
Jido Connect does it once, in one runtime path that every connector shares:

- **Find tools without an LLM.** Search installed connectors and read each
  tool's schema, scopes and risk. See [Discover and search tools](#discover-and-search-tools).
- **Check before calling.** Scopes, lease, policy and input are checked before
  any request. See [Execute a tool safely](#execute-a-tool-safely).
- **Approve agent writes.** See [Require approval before an Agent writes](#require-approval-before-an-agent-writes).
- **Use the same tool in a Jido Agent.** See [Give a Jido Agent a GitHub binding](#give-a-jido-agent-a-github-binding).
- **Accept only verified webhooks.** See [Verify a GitHub webhook](#verify-a-github-webhook).
- **Add your own service** with the same DSL. See [Define your own connector](#define-your-own-connector).

## Requirements

- Elixir 1.19 or later, and Git. The packages are not on Hex yet.
- For the Quick start and the Agent example, a GitHub token that can read
  public repositories, in the `GITHUB_TOKEN` environment variable. The other
  examples run offline.

## Installation

Clone the repository next to your application and check out the revision
this README was tested against:

```sh
git clone https://github.com/agentjido/jido_connect.git
git -C jido_connect checkout 2ee9ded4e131f39744185679baef47548131d5f8
```

Add the core package and each connector you need to `deps/0` in your
application's `mix.exs`, as path dependencies into that checkout:

```elixir
def deps do
  [
    {:jido_connect, path: "../jido_connect/apps/jido_connect"},
    {:jido_connect_github, path: "../jido_connect/apps/jido_connect_github"}
  ]
end
```

Run `mix deps.get`. Connectors find their shared packages, such as
`jido_connect_google`, inside the same checkout, so use one full checkout and
avoid paths through a symbolic link. Separate Git dependencies fail as soon
as you add a second connector, with "Dependencies have diverged".

## Quick start

This reads one pull request from a public GitHub repository. It sends one
read request to the GitHub API with your token and changes nothing.

First, create `lib/my_app/connect_host.ex` in your application. It plays the
part your application plays in production: it supplies the account record
and a short-lived credential lease. The later examples reuse it.

```elixir
defmodule MyApp.ConnectHost do
  @behaviour Jido.Connect.CredentialResolver

  alias Jido.Connect.{Connection, Context, CredentialLease}

  # Your application loads this record from its database.
  def context(actor_type \\ :user, scopes \\ ["repo"]) do
    connection =
      Connection.new!(%{
        id: "github-local",
        provider: :github,
        profile: :user,
        tenant_id: "local",
        owner_type: :user,
        owner_id: "me",
        status: :connected,
        scopes: scopes
      })

    Context.new!(%{tenant_id: "local", actor: %{id: "me", type: actor_type}, connection: connection})
  end

  # Your application reads the token from its credential store.
  def lease(%Context{connection: connection}, token) do
    CredentialLease.from_connection!(
      connection,
      %{access_token: token, github_client: Jido.Connect.GitHub.Client},
      expires_at: DateTime.add(DateTime.utc_now(), 60)
    )
  end

  @impl true
  def resolve_lease(context, _action_id, _input),
    do: {:ok, lease(context, System.fetch_env!("GITHUB_TOKEN"))}
end
```

Then save this as `quickstart.exs` in your project and, with `GITHUB_TOKEN`
set, run `mix run quickstart.exs`:

```elixir
context = MyApp.ConnectHost.context()
lease = MyApp.ConnectHost.lease(context, System.fetch_env!("GITHUB_TOKEN"))

{:ok, %{pull_request: pr}} =
  Jido.Connect.invoke(
    Jido.Connect.GitHub,
    "github.pull_request.get",
    %{repo: "agentjido/jido_connect", pull_number: 185},
    context: context,
    credential_lease: lease
  )

IO.inspect({pr.number, pr.state, pr.title})
#=> {185, "closed", "Enforce the full Plumbline standard for all 41 Connect providers"}
```

Before sending the request, Connect checked that the lease belongs to this
connection and has not expired, that the connection holds the `repo` scope
the action declares, and that the input matches the action's schema. The
token exists only in the lease. The lease also names the client module, which
tests replace with a fixture.

## How a connector call runs

Every call takes the same path, whether your code calls `Jido.Connect.invoke/4`
or a Jido Agent runs the generated Action:

```text
your application                     Jido Connect                     service
----------------                     ------------                     -------
Connection (account, scopes) --+    check connection status,
Context (tenant, actor)      --+--> lease binding and expiry,
Credential lease or resolver --+    auth profile, scopes, host policy,
Policy (optional)            --+    input schema, confirmation
                                              |
                                              v
                                    provider handler and client ----> API
                                              |
                                              v
                                    normalized map or Jido.Connect.Error
```

- **Connector.** A provider module such as `Jido.Connect.GitHub`, written with
  `use Jido.Connect`. Its Spark DSL declares auth profiles, actions, triggers,
  scopes, risk, confirmation rules and input and output schemas.
- **Generated modules.** Each connector compiles into thin
  `<Provider>.Actions.*`, `<Provider>.Sensors.*` and `<Provider>.Plugin`
  modules. They carry metadata and delegate to the core runtime; API logic
  stays in the connector's handlers and client.
- **Catalog.** Installed connectors register themselves with
  `Jido.Connect.Catalog`, which lists, searches and describes their actions and
  triggers. A connector you do not install is not compiled and does not appear.
- **Connection and Context.** A `Connection` says which account a call uses
  and which scopes it granted. A `Context` adds the tenant and the actor, such
  as a user or an agent.
- **Credential lease.** A `CredentialLease` carries short-lived credential
  fields bound to one connection. Pass one per call, or let a
  `Jido.Connect.CredentialResolver` issue one for each operation.
- **Policy and confirmation.** A `Jido.Connect.Policy` module decides whether
  this actor may use this connection for this input. Writes marked for
  confirmation go through prepare and commit with host approval.

### Host responsibilities

Jido Connect stores nothing. Your application owns connection records,
encrypted tokens, API keys and signing secrets, OAuth state, token refresh and
lease creation, tenant and actor authorization, webhook delivery
deduplication, polling checkpoints, approvals, and audit storage. Never put
raw secrets in a connection, catalog entry, Signal, telemetry event or public
payload; use `Jido.Connect.Sanitizer` before data leaves a private boundary.
[Host-owned storage](https://github.com/agentjido/jido_connect/blob/main/docs/reference/host_owned_storage.md)
describes the full boundary.

## Connectors and maturity

At revision `2ee9ded`, the umbrella registers 39 connectors with 592 actions
and 81 triggers. Each connector is its own package, named
`jido_connect_<service>`, under
[`apps/`](https://github.com/agentjido/jido_connect/tree/main/apps), with its
own README and changelog. Each connector's catalog entry marks it available
or experimental:

| Status | Connectors |
| --- | --- |
| Available (11) | GitHub, Slack, Gmail, Google Calendar, Google Drive, Google Sheets, Microsoft Calendar, Microsoft OneDrive, Microsoft Outlook Mail, Microsoft SharePoint, Webhook |
| Experimental (28) | Issues and tasks (such as Jira, Linear, Asana, Trello), CRM and support (such as HubSpot, Salesforce, Zendesk, Intercom), pages (Notion, Confluence, Google Docs), scheduling, analytics, MCP, and others |

Known limits:

- Experimental connectors can change shape and have known schema gaps, which
  the catalog page counts per connector.
- GitLab declares authentication and webhook verification but no actions or
  triggers yet. Webhook only receives events.
- MCP is a client bridge in core `jido_connect`. Connect does not publish an
  MCP server.
- `jido_connect_google`, `jido_connect_microsoft` and `jido_connect_atlassian`
  hold shared code for their product connectors and come in with them.

The [connector catalog](https://github.com/agentjido/jido_connect/blob/main/docs/reference/connector-catalog.md#all-registered-connectors)
lists every connector with its status, action and trigger counts, and an
example operation. To see what your own install provides, call
`Jido.Connect.Catalog.discover/0`, as in the first example below.

## Examples

Each example runs in the project from the Quick start, with `mix run` on a
script or in `iex -S mix`. They use `MyApp.ConnectHost` from the Quick start.
Only the Agent example contacts GitHub; the others run offline.

### Discover and search tools

The catalog works without network access or an LLM. Search is deterministic.

```elixir
alias Jido.Connect.Catalog

IO.inspect(Enum.map(Catalog.discover(), &{&1.id, &1.status}))
#=> [github: :available, mcp: :experimental]

[best | _] = Catalog.search_tools("create github issue", type: :action, provider: :github)
IO.inspect(best.tool.id)
#=> "github.issue.create"

{:ok, tool} = Catalog.describe_tool({:github, "github.issue.create"})
IO.inspect({tool.risk, tool.confirmation, tool.scopes})
#=> {:write, :required_for_ai, ["repo"]}

pack =
  Catalog.Pack.new!(%{
    id: "github_issue_triage",
    filters: %{provider: :github, type: :action, resource: :issue},
    allowed_tools: ["github.issue.list", "github.issue.create"]
  })

IO.inspect(Enum.map(Catalog.search_tools("issue", pack: pack), & &1.tool.id))
#=> ["github.issue.create", "github.issue.list"]

{:error, error} = Catalog.describe_tool({:github, "github.issue.update"}, pack: pack)
IO.inspect(error.reason)
#=> :tool_not_in_pack
```

MCP appears because core `jido_connect` includes the MCP client bridge.
`Catalog.to_map(tool)` returns the descriptor with JSON Schemas for its input
and output, ready for a form or an LLM tool definition. A pack is plain data
that limits what an agent can see and call; store it wherever you keep
configuration. Triggers can be found and described, but not called through
the action path. Optional rankers receive sanitized catalog metadata only,
never credentials or provider responses.
[Catalog packs](https://github.com/agentjido/jido_connect/blob/main/docs/catalog_packs.md)
covers filters and reviewed packs.

### Execute a tool safely

Connect rejects a call before sending anything when the host policy, the
lease, a scope or the input fails. This example sends no request: the token
`"never-sent"` never leaves the process.

```elixir
defmodule MyApp.RepoPolicy do
  @behaviour Jido.Connect.Policy

  @impl true
  def authorize(_operation, %{repo: repo}, _context, _connection) do
    if repo == "acme/app", do: :ok, else: {:error, :repo_not_allowed}
  end
end

alias MyApp.ConnectHost

read = fn context, lease, input, opts ->
  opts = [context: context, credential_lease: lease] ++ opts
  {:error, error} = Jido.Connect.invoke(Jido.Connect.GitHub, "github.pull_request.get", input, opts)
  error.reason
end

context = ConnectHost.context()
lease = ConnectHost.lease(context, "never-sent")
input = %{repo: "acme/app", pull_number: 1}
expired = %{lease | expires_at: DateTime.add(DateTime.utc_now(), -1)}

IO.inspect(read.(context, lease, %{input | repo: "other/repo"}, policy: MyApp.RepoPolicy))
#=> :policy_denied
IO.inspect(read.(ConnectHost.context(:user, []), lease, input, []))
#=> :missing_scopes
IO.inspect(read.(context, expired, input, []))
#=> :credential_lease_expired
IO.inspect(read.(context, lease, %{input | pull_number: "one"}, []))
#=> :input
```

Each error is a `Jido.Connect.Error` struct with a stable `reason`, so your
code can tell a denied policy from an expired lease. A lease issued for a
different connection fails with `:credential_connection_mismatch`.
`Jido.Connect.Catalog.call_tool/3` takes the same options and goes through
the same checks.
[Architecture](https://github.com/agentjido/jido_connect/blob/main/docs/reference/architecture.md#authorization-flow)
walks through the authorization flow.

### Require approval before an Agent writes

`github.issue.create` declares `confirmation: :required_for_ai`, so when the
actor is an agent, Connect splits the write into prepare and commit. Prepare
sends no request. This example stops at the missing approval, so it creates
no issue.

```elixir
context = MyApp.ConnectHost.context(:agent)
opts = [context: context, credential_lease: MyApp.ConnectHost.lease(context, "never-sent")]
input = %{repo: "acme/app", title: "Follow up on the flaky test"}

{:ok, prepared} = Jido.Connect.prepare(Jido.Connect.GitHub, "github.issue.create", input, opts)
IO.inspect({prepared.risk, prepared.confirmation_required?})
#=> {:write, true}

{:error, error} = Jido.Connect.commit(Jido.Connect.GitHub, prepared, input, opts)
IO.inspect(error.reason)
#=> :execution_authorization_required
```

The prepared action holds hashes and public identifiers only, so you can
store it with an approval request. To commit, pass the approval as
`execution_authorization:` and a function that validates it as
`authorization_validator:`. Commit checks the lease, connection and input
again before it calls GitHub. The
[PR triage example](https://github.com/agentjido/jido_connect/blob/main/examples/pr_triage/README.md)
runs the full approve-and-commit flow with fixture clients.

### Give a Jido Agent a GitHub binding

A `connect do` block gives an Agent named bindings to connectors and selects
the generated Actions it may use. Your application supplies each binding's
context at call time, separate from the Signal. This example reads a public
pull request with `GITHUB_TOKEN` through `MyApp.ConnectHost.resolve_lease/3`.
Save it as `agent.exs`.

```elixir
defmodule MyApp.PullRequestReader do
  alias Jido.Connect.GitHub.Actions.GetPullRequest
  alias Jido.Joi

  use Jido.Agent, name: "pull_request_reader", plugins: [Jido.Connect.Plugin]

  state do
    schema Joi.object(%{title: Joi.string() |> Joi.default("")})
  end

  connect do
    binding :github, Jido.Connect.GitHub do
      actions [GetPullRequest]
    end
  end

  routes do
    signal_source "/my_app/pull_requests"
    route "pull_request.read", __MODULE__.Read, as: :read
  end

  defmodule Read do
    use Jido.Flow,
      name: "read_pull_request",
      schema: Joi.object(%{repo: Joi.string(), pull_number: Joi.integer()})

    flow do
      step "fetch", action: GetPullRequest, params: input()
      step "title", pr <- result("fetch", :pull_request), do: {:ok, %{title: pr.title}}
      output result("title")
    end
  end
end

binding = %{integration_context: MyApp.ConnectHost.context(:agent), credential_resolver: MyApp.ConnectHost}
{:ok, _} = Jido.start(name: MyApp.Jido)
{:ok, server} = Jido.start_agent(MyApp.Jido, MyApp.PullRequestReader, id: "reader-1")
:ok = Jido.AgentServer.await_ready(server)

signal = MyApp.PullRequestReader.read_signal!(%{repo: "agentjido/jido_connect", pull_number: 185})
{:ok, %{status: :committed}} = Jido.AgentServer.call(server, signal, context: %{connect: %{github: binding}})
IO.inspect(Jido.AgentServer.snapshot(server).agent.state)
#=> %{title: "Enforce the full Plumbline standard for all 41 Connect providers"}
```

Connect matched the Flow step to the `:github` binding, asked the resolver
for a lease for this operation, ran the checks from the Quick start, and
committed the title to the Agent's state. A read needs no approval, even for
an agent actor. The [Connect lessons](https://github.com/agentjido/jido_connect/blob/main/examples/00_start_here/README.md)
continue with Sensors, two bindings in one Agent, credential rotation and
webhooks, each with an offline test.

### Verify a GitHub webhook

`Jido.Connect.GitHub.Webhook` checks the signature on the raw request body and
normalizes the event. This example signs a synthetic delivery with a local
test secret, so it runs offline.

```elixir
alias Jido.Connect.GitHub.Webhook

secret = "local-test-secret"
pr = %{number: 7, title: "Add retries", state: "open"}
body = Jason.encode!(%{action: "opened", repository: %{full_name: "acme/app"}, pull_request: pr})
signature = "sha256=" <> Base.encode16(:crypto.mac(:hmac, :sha256, secret, body), case: :lower)

headers = %{
  "x-github-event" => "pull_request",
  "x-github-delivery" => "delivery-1",
  "x-hub-signature-256" => signature
}

{:ok, delivery} = Webhook.verify_delivery(body, headers, secret)
IO.inspect({delivery.event, delivery.normalized_signal.repo, delivery.normalized_signal.title})
#=> {"pull_request", "acme/app", "Add retries"}

forged = %{headers | "x-hub-signature-256" => "sha256=00"}
{:error, error} = Webhook.verify_delivery(body, forged, secret)
IO.inspect(error.reason)
#=> :invalid_signature

{:ok, repeat} = Webhook.verify_delivery(body, headers, secret, seen_delivery_ids: ["delivery-1"])
IO.inspect(repeat.duplicate?)
#=> true
```

In production, your endpoint must pass the raw body, not re-encoded JSON, and
store delivery IDs to detect repeats. The webhook signing secret is separate
from the token the connector uses for API calls.
[GitHub webhooks](https://github.com/agentjido/jido_connect/blob/main/docs/providers/github/github_webhooks.md)
covers setup and events, and
[lesson 05](https://github.com/agentjido/jido_connect/blob/main/examples/00_start_here/00_05_github_webhook/README.md)
routes a verified webhook to an Agent.

### Define your own connector

A connector is a module that uses the DSL, plus handlers for its actions. This
one wraps a fictional notes service with an API key, so it runs offline. Save
it as `lib/my_app/notes.ex`.

```elixir
defmodule MyApp.Notes do
  use Jido.Connect

  integration do
    id :notes
    name "Notes"
    category :productivity
  end

  auth do
    api_key :key do
      owner :tenant
      subject :workspace
      setup :api_key
      credential_fields [:api_key]
      lease_fields [:api_key]
      scopes ["notes:read"]
    end
  end

  actions do
    action :list_notes do
      id "notes.note.list"
      resource :note
      verb :list
      data_classification :workspace_content
      handler MyApp.Notes.ListNotes
      effect :read

      access do
        auth :key
        scopes ["notes:read"]
      end

      input do
        field :folder, :string, required?: true
      end

      output do
        field :notes, {:array, :map}
      end
    end
  end
end

defmodule MyApp.Notes.ListNotes do
  def run(%{folder: folder}, %{credentials: %{api_key: _api_key}}) do
    {:ok, %{notes: [%{folder: folder, title: "Ship the README"}]}}
  end
end
```

Then call it like any other connector:

```elixir
alias Jido.Connect.{Connection, Context, CredentialLease}

connection =
  Connection.new!(%{id: "notes-local", provider: :notes, profile: :key, tenant_id: "local",
    owner_type: :tenant, owner_id: "local", status: :connected, scopes: ["notes:read"]})

context = Context.new!(%{tenant_id: "local", actor: %{id: "me", type: :user}, connection: connection})
expires_at = DateTime.add(DateTime.utc_now(), 60)
lease = CredentialLease.from_connection!(connection, %{api_key: "local-test-key"}, expires_at: expires_at)

{:ok, %{notes: [note]}} =
  Jido.Connect.invoke(MyApp.Notes, "notes.note.list", %{folder: "inbox"}, context: context, credential_lease: lease)

IO.inspect({note.folder, note.title})
#=> {"inbox", "Ship the README"}
```

The DSL also generated `MyApp.Notes.Actions.ListNotes`, a Jido Action you can
use in a Flow or an Agent binding. Every action and trigger must declare
`resource`, `verb` and `data_classification`, and a write must declare its
confirmation rule. The handler reads credentials only from the lease.
[Authoring integrations](https://github.com/agentjido/jido_connect/blob/main/docs/guides/authoring_integrations.md)
covers triggers, policies and scope resolvers, and the
[connector authoring guide](https://github.com/agentjido/jido_connect/blob/main/apps/jido_connect/guides/authoring_connector.md)
covers package layout and the `mix jido.connect.gen.provider` scaffold.

## Configuration essentials

Two settings in `config/config.exs` matter for most hosts that let agents
call connectors:

```elixir
import Config

config :jido_connect,
  direct_mutation_mode: :deny,
  catalog_modules: [MyApp.Notes]
```

- `direct_mutation_mode: :deny` makes `Jido.Connect.invoke/4` refuse a write
  that needs confirmation, with `:execution_authorization_required`, so an
  agent's writes must go through prepare and commit. The default, `:allow`,
  runs the write and logs a deprecation warning.
- `catalog_modules` adds connectors that live in your application, such as
  `MyApp.Notes`, to `Catalog.discover/0`. Installed connector packages
  register themselves and need no entry.

Credentials need no configuration in Connect. Your application supplies them
per call as leases. The [core package README](https://github.com/agentjido/jido_connect/blob/main/apps/jido_connect/README.md)
covers the MCP bridge settings, and each connector's README covers its own
OAuth and app settings.

## When to use something else

- If your application runs on Jido 2, use the
  [`v2.x` branch](https://github.com/agentjido/jido_connect/tree/v2.x), which
  keeps Jido, Action and Signal 2.
- If you call one service from your own code, with no agents, shared accounts
  or per-actor policy, Req or the service's SDK is less to learn.
- If you need to serve tools to other programs over MCP, Connect cannot do it:
  it is an MCP client only.

## Documentation

Learn the model:

- [Connect lessons](https://github.com/agentjido/jido_connect/blob/main/examples/00_start_here/README.md)
  build Agents that read GitHub and Slack, offline and live.
- [Architecture](https://github.com/agentjido/jido_connect/blob/main/docs/reference/architecture.md)
  explains how the core, connector packages and host fit together.

Build and run:

- [Authoring integrations](https://github.com/agentjido/jido_connect/blob/main/docs/guides/authoring_integrations.md)
  covers actions, triggers, policies and scopes.
- [Generated Jido modules](https://github.com/agentjido/jido_connect/blob/main/docs/guides/generated_jido_modules.md)
  describes the Actions, Sensors and Plugin each connector compiles.
- [Host-owned storage](https://github.com/agentjido/jido_connect/blob/main/docs/reference/host_owned_storage.md)
  lists what your application stores and why.
- [Demo host](https://github.com/agentjido/jido_connect/blob/main/dev/demo/README.md)
  runs local OAuth, webhook and catalog tests in Phoenix.

Reference:

- [Core package](https://github.com/agentjido/jido_connect/blob/main/apps/jido_connect/README.md)
  documents the `Jido.Connect` API, contracts and the MCP bridge.
- [Connector catalog](https://github.com/agentjido/jido_connect/blob/main/docs/reference/connector-catalog.md)
  lists every connector, its status and its operations.
- [Provider guides](https://github.com/agentjido/jido_connect/blob/main/docs/README.md#provider-guides)
  cover authentication, scopes and webhooks for each service.

## Versions and support

- **Release:** none on Hex yet. On `main`, core `jido_connect` is 0.9.0, a
  release candidate, and the connectors are 0.8.0. Install from a pinned
  revision. Before 1.0, any revision of `main` can change APIs, and the v3
  line has no compatibility promise between Jido prereleases.
- **Elixir and OTP:** Elixir `~> 1.19`. CI runs the tests on Elixir 1.19.5
  with OTP 28.3 and the Plumbline API checks on Elixir 1.20 with OTP 29.
- **Maintenance:** `main` gets v3 features and fixes. `v2.x` gets bug,
  security and compatibility fixes for Jido 2 applications, with no end date
  announced. `release/2.0` and `release/3.0` are kept for history only. See
  [Branch support](https://github.com/agentjido/jido_connect/blob/main/docs/releases/branch_support.md).
- **Security:** report vulnerabilities privately through
  [GitHub private vulnerability reporting](https://github.com/agentjido/jido_connect/security/advisories/new),
  never in a public issue. The
  [security policy](https://github.com/agentjido/jido_connect/blob/main/SECURITY.md)
  says what to include and what to expect.
  [Dependabot](https://github.com/agentjido/jido_connect/blob/main/.github/dependabot.yml)
  opens dependency update pull requests. Release notes are in the
  [changelog](https://github.com/agentjido/jido_connect/blob/main/CHANGELOG.md).

## Community and contributing

Ask questions on [Discord](https://jido.run/discord) and report bugs in
[GitHub issues](https://github.com/agentjido/jido_connect/issues).
[CONTRIBUTING.md](https://github.com/agentjido/jido_connect/blob/main/CONTRIBUTING.md)
covers local setup, the quality checks, the demo host and package boundaries.

## License

Jido Connect is released under the
[MIT License](https://github.com/agentjido/jido_connect/blob/main/LICENSE).
