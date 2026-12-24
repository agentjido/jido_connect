# Jido Connect

> **Choose a compatibility branch before you start.**
> **`main` is the Jido v3 line.** Jido v2 maintenance lives on `v2.x`.
> The v3 line uses prerelease dependencies. See
> [Branch support](docs/releases/branch_support.md).

Jido Connect is an integration framework for Elixir and Jido. It turns service
APIs into typed Jido actions, sensors, plugins, and catalog tools.

The repository is an Elixir umbrella. It contains a small core runtime, shared
provider foundations, and independent connector packages. A host application
can install only the connectors that it needs.

> **Release status:** Core `jido_connect` is a `0.9.0` release candidate. The
> connector packages remain at `0.8.0`. The packages are not yet published on
> Hex. Use local path dependencies for development and evaluation. Release and
> Hex publishing need explicit approval.

Find setup instructions, provider guides, design records and V3 examples
in the [documentation index](https://github.com/agentjido/jido_connect/tree/main/docs)
or open `docs/README.md` in this checkout.

## What Jido Connect Provides

- A Spark DSL for integration metadata, authentication profiles, policies,
  actions, triggers, schemas, and catalog data.
- Generated Jido action, sensor, and plugin modules.
- One authorization path for connections, short-lived credential leases,
  scopes, policy checks, risk, and confirmation.
- Deterministic catalog discovery, search, description, and tool execution.
- Normalized errors, provider responses, webhook deliveries, and checkpoints.
- Sanitized telemetry and public payloads.
- Provider clients, normalizers, webhook helpers, and catalog packs.
- A Phoenix demo host for local OAuth, webhook, catalog, and action tests.

## Architecture

The core package owns common contracts and runtime rules. Connector packages
own provider API behavior. The host owns credentials, persistence, policy, and
audit data.

```mermaid
flowchart LR
    A["Connector Spark DSL"] --> B["Generated actions, sensors, and plugin"]
    B --> C["Jido.Connect authorization runtime"]
    C --> D["Provider handler and client"]
    D --> E["External service API"]
    F["Host application"] --> C
    F --> G["Credential and connection storage"]
    F --> H["Policy, webhook dedupe, and audit storage"]
```

Every connector uses the same main flow:

1. The connector declares its contract with `use Jido.Connect`.
2. Jido Connect compiles thin action, sensor, and plugin modules.
3. A host resolves a connection and a short-lived credential lease.
4. The core runtime validates the auth profile, lease binding, scopes, policy,
   risk, and confirmation rules.
5. The provider handler calls the service API.
6. The connector returns normalized data or a `Jido.Connect.Error`.

For more detail, see [Architecture](docs/reference/architecture.md),
[Connector Authoring](docs/guides/authoring_integrations.md),
[Generated Modules](docs/guides/generated_jido_modules.md), and the
[MCP Bridge Guide](apps/jido_connect/guides/mcp_bridge.md).

## Packages

The umbrella contains 42 Mix projects. Core `jido_connect` is at `0.9.0`. The
connector packages remain at `0.8.0`.

### Core and shared foundations

| Package | Purpose |
| --- | --- |
| `jido_connect` | Spark DSL, runtime contracts, authorization, catalog, generated modules, the MCP client bridge, telemetry, sanitization, and normalized errors |
| `jido_connect_atlassian` | Shared Atlassian Document Format conversion for Jira and Confluence |
| `jido_connect_google` | Shared Google OAuth, service-account, scope, transport, pagination, and checkpoint support |
| `jido_connect_microsoft` | Shared Microsoft identity and Graph transport support |
| `jido_connect_webhook` | Generic inbound webhook verification and normalization primitives |

### Service connectors

| Product area | Packages |
| --- | --- |
| Collaboration and development | `jido_connect_bitbucket`, `jido_connect_confluence`, `jido_connect_github`, `jido_connect_gitlab`, `jido_connect_jira`, `jido_connect_linear`, `jido_connect_slack`, `jido_connect_trello`, `jido_connect_x` |
| CRM and customer service | `jido_connect_hubspot`, `jido_connect_intercom`, `jido_connect_salesforce`, `jido_connect_zendesk` |
| Work and data | `jido_connect_airtable`, `jido_connect_asana`, `jido_connect_nextcloud`, `jido_connect_notion`, `jido_connect_posthog`, `jido_connect_things` |
| Scheduling | `jido_connect_calcom`, `jido_connect_calendly` |
| Google Workspace | `jido_connect_gmail`, `jido_connect_google_calendar`, `jido_connect_google_contacts`, `jido_connect_google_docs`, `jido_connect_google_drive`, `jido_connect_google_forms`, `jido_connect_google_meet`, `jido_connect_google_sheets`, `jido_connect_google_slides`, `jido_connect_google_tasks` |
| Google data | `jido_connect_google_analytics`, `jido_connect_google_search_console` |
| Microsoft 365 | `jido_connect_microsoft_calendar`, `jido_connect_microsoft_onedrive`, `jido_connect_microsoft_outlook`, `jido_connect_microsoft_sharepoint` |

Each connector has its own README, changelog, package metadata, source tree, and
tests under `apps/`. Connector coverage and maturity differ. Use the connector
catalog status and its package README as the source of truth.

## Local Setup

Requirements:

- Erlang/OTP 28
- Elixir 1.19 or later
- Git

Clone the repository and install the umbrella dependencies:

```sh
git clone https://github.com/agentjido/jido_connect.git
cd jido_connect
mix deps.get
mix quality
```

`mix quality` checks formatting, compiles with warnings as errors, and runs the
umbrella tests.

## Agent Examples

Follow the [Connect Agent examples](examples/README.md) to use the Jido v3
`connect do` block with GitHub and Slack. Run the tests offline with
`mix test.examples --warnings-as-errors`. Each lesson has an opt-in live
runner that uses credentials from the host environment.

## Use a Connector in a Host Application

The packages are not on Hex. Check out the full Connect umbrella at the
revision you want to use. In the host's `mix.exs`, use path dependencies
directly to the app folders in that same checkout. Avoid paths through a
symbolic link to the checkout.

Use the full checkout because providers resolve their umbrella dependencies
as sibling app paths. With separate sparse Git dependencies, Mix resolves
those sibling paths separately from the host's Git dependencies and reports
diverged dependencies.

For example, a host next to a `jido_connect` checkout can use GitHub as follows:

```elixir
def deps do
  [
    {:jido_connect, path: "../jido_connect/apps/jido_connect"},
    {:jido_connect_github, path: "../jido_connect/apps/jido_connect_github"}
  ]
end
```

For Google product connectors, also include `jido_connect_google` from
the same checkout. See the [Google Forms](apps/jido_connect_google_forms/README.md#installation)
and [Google Sheets](apps/jido_connect_google_sheets/README.md#installation)
examples. Run `mix deps.get` and `mix compile` in the host application.

An uninstalled connector is not compiled and does not appear in catalog
discovery. Connector packages self-register their integration modules through
application metadata.

After the packages are published on Hex, the intended dependency form is:

```elixir
{:jido_connect_github, "~> 0.8"}
```

The connector package brings in the compatible core package.

## Discover and Search Tools

Installed connectors register themselves with `Jido.Connect.Catalog`:

```elixir
Jido.Connect.Catalog.discover()
#=> [%Jido.Connect.Catalog.Entry{id: :github, ...}]
```

Search is deterministic and works without an LLM:

```elixir
Jido.Connect.Catalog.search_tools("create github issue",
  type: :action,
  provider: :github
)
```

Describe a tool before a UI or agent collects its input:

```elixir
{:ok, descriptor} =
  Jido.Connect.Catalog.describe_tool(
    {:github, "github.issue.create"},
    modules: [Jido.Connect.GitHub]
  )

Jido.Connect.Catalog.to_map(descriptor)
```

Catalog packs provide restricted views of installed tools:

```elixir
pack =
  Jido.Connect.Catalog.Pack.new!(%{
    id: "safe_github_issues",
    filters: %{provider: :github, type: :action, resource: :issue},
    allowed_tools: ["github.issue.list", "github.issue.create"]
  })

Jido.Connect.Catalog.search_tools("issue",
  modules: [Jido.Connect.GitHub],
  pack: pack
)
```

Optional rankers receive sanitized catalog metadata only. They do not receive
credentials, credential leases, provider responses, or private host context.

## Execute a Tool Safely

`Jido.Connect.Catalog.call_tool/3` delegates to the common execution runtime.
It does not bypass authorization:

```elixir
Jido.Connect.Catalog.call_tool(
  {:github, "github.issue.create"},
  %{repo: "acme/app", title: "Follow up"},
  modules: [Jido.Connect.GitHub],
  context: context,
  credential_lease: credential_lease
)
```

The runtime checks:

- connection state and ownership
- credential lease state, expiry, and connection binding
- allowed authentication profiles
- static and input-dependent scopes
- host policy decisions
- tool risk and confirmation rules

Triggers are discoverable and describable. They are not executable through the
action call path.

## Host Responsibilities

Jido Connect stays storage-free. A host application must own:

- durable connection records
- encrypted access tokens, refresh tokens, API keys, and signing secrets
- OAuth state and callback sessions
- credential refresh and short-lived lease creation
- tenant, actor, and shared-resource authorization
- webhook delivery deduplication
- polling checkpoint persistence
- audit and retention storage

Never put raw secrets in a connection struct, catalog entry, signal, telemetry
event, or public payload. Use `Jido.Connect.CredentialLease` for short-lived
credential material. Use `Jido.Connect.Sanitizer` before data leaves a private
runtime boundary.

See [Host-owned Storage](docs/reference/host_owned_storage.md) for the full boundary.

## Generated Jido Modules

Every provider built with `use Jido.Connect` generates thin modules:

- `<Provider>.Actions.*`
- `<Provider>.Sensors.*`
- `<Provider>.Plugin`

These modules carry metadata and delegate to the core runtime. Provider API
logic remains in capability-focused clients and handlers.

## Create a Connector

Start with the authoring guide:

- [Authoring Integrations](docs/guides/authoring_integrations.md)
- [Connector Authoring Guide](apps/jido_connect/guides/authoring_connector.md)
- [Generated Jido Modules](docs/guides/generated_jido_modules.md)
- [Google Connector Conventions](docs/providers/google/google_connector_conventions.md)

A connector normally defines:

- integration and catalog metadata
- authentication profiles
- reusable schemas
- actions and triggers grouped by capability
- provider clients and response normalization
- scope resolution
- webhook verification and event normalization
- catalog packs and tests

Keep generated modules thin. Keep provider API behavior in provider clients and
handlers. Keep persistence and secret storage in the host.

## Demo Host

`dev/demo` is a local Phoenix host. It demonstrates provider setup, OAuth
callbacks, webhooks, catalog discovery, and action execution. It is not part of
the published packages.

```sh
cd dev/demo
mix deps.get
mix phx.server
```

For a public callback URL, run this from the repository root in another shell:

```sh
mix jido.connect.ngrok --port 4000
```

Copy `.env.example` to `.env` for local credentials. Git ignores `.env`. Never
commit provider secrets.

## Verification

Run the umbrella quality gate from the repository root:

```sh
mix quality
```

Run the demo checks separately:

```sh
cd dev/demo
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

Live tests are opt-in and require provider-specific environment variables. See
the connector README before you run a live test.

## Dependency Maintenance

GitHub Dependabot monitors Mix, demo, factory, and GitHub Actions dependencies.
It opens grouped update pull requests against `main`. Security alerts and
security update pull requests are enabled for the repository.

Before a release candidate, review dependency advisories and run all quality
gates. See [Release Checklist](docs/releases/release_checklist.md).

## Repository Layout

```text
apps/                   Core, foundation, bridge, and connector packages
config/                 Umbrella configuration
dev/demo/               Local Phoenix host
docs/                   Documentation index, guides, examples and plans
examples/               Runnable Jido v3 Agent lessons
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Jido Connect is available under the [MIT License](LICENSE).
