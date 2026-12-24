# Authoring A Jido Connect Provider

Provider packages should stay thin. The core `jido_connect` package owns the
runtime contracts, generated Jido adapter behavior, auth/credential boundaries,
scope checks, availability checks, and common provider helper APIs.

## Shape

A provider package should follow this layout:

- `lib/jido_connect/<provider>/integration.ex`
- `lib/jido_connect/<provider>/oauth.ex`
- `lib/jido_connect/<provider>/client.ex`
- `lib/jido_connect/<provider>/webhook.ex`
- `lib/jido_connect/<provider>/scope_resolver.ex` when scopes depend on input
- `lib/jido_connect/<provider>/handlers/actions/*`
- `lib/jido_connect/<provider>/handlers/triggers/*`
- `test/jido_connect/<provider>/*_test.exs`

Start a scaffold with:

```sh
mix jido.connect.gen.provider google_sheets
```

By default, the generated package depends on `{:jido_connect, "~> 3.0"}` from
Hex. The v3 core package is not published to Hex yet, so `mix deps.get`
cannot resolve that dependency. Until it is published, pass `--local-path`:
`mix jido.connect.gen.provider google_sheets --local-path ../jido_connect`.
The path is relative to the generated provider package, not the shell's
current directory. Replace the path dependency with the Hex dependency before
publishing a provider package.

## Minimal Provider

Use the canonical `effect` and `access` forms. Every action and trigger must
declare `resource`, `verb`, and `data_classification`. `verb` must be a value
from `Jido.Connect.Taxonomy.verbs/0`. `data_classification` must be one of
`Jido.Connect.Taxonomy.data_classifications/0`: `:external_tool_input`,
`:financial_data`, `:identity`, `:message_content`, `:personal_data`,
`:tool_metadata`, `:workspace_content`, or `:workspace_metadata`. `effect`
takes a risk from `Jido.Connect.Taxonomy.risks/0`. A mutating effect must also
set `confirmation`, for example `effect :write, confirmation: :required_for_ai`.

```elixir
defmodule Jido.Connect.Acme do
  use Jido.Connect

  integration do
    id :acme
    name "Acme"
    description "Acme connector."
    category :productivity
  end

  auth do
    oauth2 :user do
      default? true
      owner :app_user
      subject :user
      setup :oauth2_authorization_code
      authorize_url "https://acme.example/oauth/authorize"
      token_url "https://acme.example/oauth/token"
      token_field :access_token
      credential_fields [:access_token]
      lease_fields [:access_token]
      scopes ["items:read"]
      default_scopes ["items:read"]
    end
  end

  policies do
    policy :connection_access do
      label "Connection access"
      decision :allow_operation
    end
  end

  actions do
    action :list_items do
      id "acme.item.list"
      resource :item
      verb :list
      data_classification :workspace_metadata
      label "List items"
      handler Jido.Connect.Acme.Handlers.Actions.ListItems
      effect :read

      access do
        auth :user
        policies [:connection_access]
        scopes ["items:read"]
      end

      input do
        field :folder, :string, required?: true
      end

      output do
        field :items, {:array, :map}
      end
    end
  end
end
```

This compiles `Jido.Connect.Acme.Actions.ListItems`. The scaffold puts actions
in a `Spark.Dsl.Fragment` and lists it in `use Jido.Connect, fragments: [...]`.

## Rules

- Generated Jido modules must stay thin adapters.
- Provider handlers read credentials only from `CredentialLease.fields`.
- Raw credentials never go through plugin config or agent context.
- Actions and triggers declare all supported auth profiles in the DSL.
- Use a scope resolver when required scopes depend on action params.
- Normalize provider API failures into `Jido.Connect.Error.ProviderError`.
- Verify webhooks with pure functions and return normalized signal payloads.
- Keep durable connection storage and credential storage in the host app.

## Core Helpers

- `Jido.Connect.OAuth` builds common OAuth URLs and Req defaults.
- `Jido.Connect.Http` builds common bearer requests and provider errors.
- `Jido.Connect.Webhook` verifies HMAC signatures and decodes JSON payloads.
- `Jido.Connect.Polling` handles checkpoint params and latest checkpoints.
- `Jido.Connect.Catalog` derives host-facing catalog metadata from integration
  specs and generated projections.
