# Contributing

`jido_connect` is an umbrella of Jido connector packages. Keep changes scoped to
the package that owns the behavior, and keep provider business logic out of
generated Jido modules.

## Local Setup

You need Erlang/OTP 28, Elixir 1.19 or later, and Git. Clone the repository
and install the umbrella dependencies:

```sh
git clone https://github.com/agentjido/jido_connect.git
cd jido_connect
mix deps.get
mix quality
```

The repository is laid out as follows:

```text
apps/                   Core, foundation, bridge, and connector packages
config/                 Umbrella configuration
dev/demo/               Local Phoenix host
docs/                   Documentation index, guides, examples and plans
examples/               Runnable Jido v3 Agent lessons
```

From the umbrella root, check Slack input validation offline:

```sh
mix test apps/jido_connect_slack/test/invalid_input_test.exs --seed 0
```

This runs one test file. For the umbrella-wide `mix quality` gate, see
[Local Checks](#local-checks).

## Local Checks

Run the umbrella quality gate before opening a PR:

```sh
mix quality
```

The gate checks compilation with warnings as errors, formatting, and tests.
Live tests are opt-in and need provider-specific environment variables. Read
the connector README and [Live smoke tests](docs/live_smoke_tests.md) before
you run one.

### Plumbline

Use Elixir 1.20 and OTP 29. Run Plumbline in the package directory. For
example, to check Airtable, run these commands from the umbrella root.

```sh
mix deps.get --check-locked
cd apps/jido_connect_airtable
mix plumbline
```

CI runs the full Jido standard for core and every provider. The Elixir
1.19 job runs the regular tests without Plumbline. Each new provider
needs its own `.plumbline.exs` and `test/plumbline/api_test.exs`.
The CI loop includes each directory that matches `apps/jido_connect_*`.

To repeat the CI assessment for all packages, run this from the umbrella
root after you install the dependencies.

```sh
for app in apps/jido_connect apps/jido_connect_*; do
  (cd "$app" && mix plumbline) || exit 1
done
```

Review changes to exported functions, types and structs before you edit
`test/plumbline/api_test.exs`. To inspect a module, run
`mix run --no-start -e 'IO.inspect(Plumbline.API.read(Jido.Connect.Airtable.Base))'`
in the Airtable package. Update only declarations that you intend to change.
Run the API check and the package tests again.

For the demo harness:

```sh
cd dev/demo
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

## Package Boundaries

- `apps/jido_connect` owns DSL contracts, runtime authorization, generated Jido
  adapter behavior, error taxonomy, telemetry, and shared helper APIs.
- Provider packages own DSL declarations, auth helpers, provider clients,
  handlers, webhooks, scope resolvers, and provider-specific tests.
- `dev/demo` is a local host harness. Do not move demo persistence or UI
  contracts into published packages.

## Error And Observability Rules

- Return `Jido.Connect.Error` structs from package boundaries.
- Serialize public failures through `Jido.Connect.Error.to_map/1`.
- Emit telemetry through `Jido.Connect.Telemetry`.
- Sanitize logs, telemetry, and public payloads with `Jido.Connect.Sanitizer`.
- Never put raw credentials in plugin config, agent context, telemetry metadata,
  or public error details.

## Git Hygiene

Use conventional commit prefixes where practical, such as `feat:`, `fix:`,
`docs:`, `refactor:`, `test:`, and `chore:`.

Do not commit generated `cover/`, `doc/`, `_build/`, `deps/`, `.env`, or
`.secrets/` output.

## Compatibility Branches

Read [Branch support](docs/releases/branch_support.md) before starting work. Target
`v2.x` for v2 fixes and `main` for v3 work. Test each backport on
its own branch. Do not merge the v3 branch into the v2 branch.
