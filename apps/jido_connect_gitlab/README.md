# Jido Connect GitLab

`jido_connect_gitlab` is the GitLab provider package for `jido_connect`.

It includes:

- `Jido.Connect.GitLab`, a Spark-authored provider that compiles into Jido tools
- OAuth2 helpers in `Jido.Connect.GitLab.OAuth`
- Scope resolver in `Jido.Connect.GitLab.ScopeResolver`

The Spark DSL declaration lives in `lib/jido_connect/gitlab.ex`.

## Status

This is an **experimental** scaffold. Action fragments, trigger fragments,
normalized structs, and webhook support will be added in subsequent waves.

## Installation

```elixir
def deps do
  [
    {:jido_connect_gitlab, "~> 0.8"}
  ]
end
```

## Auth Profiles

The provider supports two authentication profiles for GitLab:

- **OAuth2** (`:oauth2_user`): Standard OAuth2 authorization code flow
  with PKCE against the GitLab authorization server. Grants scoped
  access on behalf of a GitLab user. Supports refresh and revocation.

- **PAT** (`:pat`): GitLab personal access token passed as a Bearer token.
  Recommended for server-to-server integrations, development, and CI.

## GitLab API Scopes

| Scope | Description |
|---|---|
| `api` | Full access to the API |
| `read_api` | Read-only access to the API |
| `read_repository` | Read-only access to repositories |
| `write_repository` | Write access to repositories |

Read scopes are included in both default scope sets. The `api` and
`write_repository` scopes are optional for the OAuth2 profile and should
be requested only when mutation actions are needed.

## Register a GitLab OAuth application

Your host must handle `GET /integrations/gitlab/oauth/callback`. If you
use webhooks, implement `POST /integrations/gitlab/webhook` and configure
the webhook separately. The bundled `dev/demo` app does not implement
these routes. The tasks print example URLs for your host.

From the umbrella root, start a tunnel to your host if you need a public URL.

```sh
mix jido.connect.gitlab.ngrok --port 4000
```

In another terminal, generate the application settings. Set `--url` to the
public URL of your host, or omit it to use the active HTTPS tunnel.

```sh
mix jido.connect.gitlab.app.manifest --url https://demo.example.com
```

The task saves the settings in `.secrets/gitlab-app-manifest.json`. Open
the printed Applications page, register the application and save the
instance URL, client ID and secret in a private `.env` file. The default
scope is `read_api`. Use `--scopes` with a comma-separated list to change it.

For a self-managed instance, add `--gitlab-url https://gitlab.example.com`.
An instance administrator with an authenticated `glab` session can also
run the printed `mix jido.connect.gitlab.app.create` command. It uses the
same name, scopes and URLs. It saves the API response in
`.secrets/gitlab-app.json` and updates `.env`. Both files use mode `0600`.
For GitLab.com or an instance with a path prefix or custom port, use the
Applications page.

## Self-Hosted GitLab

Set `GITLAB_BASE_URL` to your HTTPS instance URL before you start the host.
The OAuth helpers use that URL for authorization, code exchange, refresh
and revocation. If unset, it defaults to `https://gitlab.com`. The `:base_url`
option overrides the environment. An explicit `:authorize_url`, `:token_url`
or `:revoke_url` takes precedence for that endpoint.

```elixir
OAuth.authorize_url(
  client_id: "client",
  redirect_uri: "https://demo.test/callback",
  state: "state",
  authorize_url: "https://gitlab.example.com/oauth/authorize"
)

OAuth.exchange_code("code",
  client_id: "client",
  client_secret: "secret",
  redirect_uri: "https://demo.test/callback",
  token_url: "https://gitlab.example.com/oauth/token"
)
```

## Live-Test Guidance

The offline test suite exercises provider metadata, auth profiles,
generated plugin surface, and OAuth helpers through injected fake
clients and does **not** call live GitLab APIs.

### Environment Variables for Live Testing

```sh
export GITLAB_CLIENT_ID="your-client-id"
export GITLAB_CLIENT_SECRET="your-client-secret"
# Never commit these values to version control.
```

## Package Quality Gates

The GitLab package enforces these quality gates:

- **Formatting**: `mix format --check-formatted` must pass.
- **Compilation**: `mix compile --warnings-as-errors` must pass.
- **Test coverage**: `mix test --cover` must meet the 80% threshold configured
  in `mix.exs`.
- **Quality alias**: `mix quality` runs all three gates in sequence.

Run focused quality checks from the package root:

```sh
cd apps/jido_connect_gitlab
mix quality
```

Or from the umbrella root:

```sh
mix test apps/jido_connect_gitlab/test --no-deps-check
```
