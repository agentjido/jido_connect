defmodule Jido.Connect.PostHog do
  @moduledoc """
  PostHog analytics integration authored with the `Jido.Connect` Spark DSL.

  This module is the provider declaration. It compiles into hidden generated
  adapter modules under provider-specific Actions and Plugin namespaces.

  ## Auth Profiles

  The provider supports two authentication profiles:

  - **Project API key** (`:project_api_key`): PostHog project API key sent
    via the `Authorization: Bearer <key>` header. Suitable for read-only
    queries and event capture within a single project.

  - **Personal API key** (`:personal_api_key`): PostHog personal API key sent
    via the `Authorization: Bearer <key>` header. Grants access across
    projects and supports write operations. Recommended for server-to-server
    integrations and CI.

  - **OAuth user** (`:oauth2_user`): OAuth 2.0 authorization code flow with
    mandatory PKCE, refresh, and revocation against PostHog Cloud (US/EU) or
    a self-hosted instance. CIMD clients pass an explicit region; DCR clients
    may use the `https://oauth.posthog.com` router. Uses PostHog's
    real API scopes (`query:read`, `person:read`, `insight:read`,
    `feature_flag:read`, ...). Opt-in. See `Jido.Connect.PostHog.OAuth`.

  ## Host Override

  The transport boundary reads `posthog_api_base_url` from application env,
  defaulting to `https://app.posthog.com`. Self-hosted PostHog deployments
  override this at runtime or via config.

  ## PostHog Scopes

  The provider declares PostHog permission scopes:

  - `events:read` / `events:write`
  - `persons:read` / `persons:write`
  - `insights:read`
  - `feature_flags:read` / `feature_flags:write`
  """

  use Jido.Connect,
    fragments: [
      Jido.Connect.PostHog.Actions.Events,
      Jido.Connect.PostHog.Actions.EventCapture,
      Jido.Connect.PostHog.Actions.Persons,
      Jido.Connect.PostHog.Actions.Insights,
      Jido.Connect.PostHog.Actions.Query,
      Jido.Connect.PostHog.Actions.FeatureFlags,
      Jido.Connect.PostHog.Triggers.LogAlerts
    ]

  defdelegate catalog_packs, to: Jido.Connect.PostHog.CatalogPacks, as: :all

  integration do
    id(:posthog)
    name("PostHog")

    description("PostHog product analytics, feature flags, and event tracking.")

    category(:data)
    docs(["https://posthog.com/docs/api"])
  end

  catalog do
    package(:jido_connect_posthog)
    status(:experimental)
    tags([:analytics, :events, :feature_flags, :product_analytics])
  end

  auth do
    api_key :project_api_key do
      default?(true)
      owner(:app_user)
      subject(:project)
      label("PostHog project API key")
      setup :api_key_bearer_token
      credential_fields([:api_key, :project_id])
      lease_fields([:api_key, :project_id])

      scopes([
        "events:read",
        "persons:read",
        "insights:read"
      ])

      default_scopes([
        "events:read",
        "persons:read",
        "insights:read"
      ])
    end

    api_key :personal_api_key do
      default?(false)
      owner(:app_user)
      subject(:user)
      label("PostHog personal API key")
      setup :api_key_bearer_token
      credential_fields([:api_key, :project_id])
      lease_fields([:api_key, :project_id])

      scopes([
        "events:read",
        "events:write",
        "persons:read",
        "persons:write",
        "insights:read",
        "feature_flags:read",
        "feature_flags:write"
      ])

      default_scopes([
        "events:read",
        "persons:read",
        "insights:read"
      ])
    end

    oauth2 :oauth2_user do
      default?(false)
      owner(:app_user)
      subject(:user)
      label("PostHog OAuth user")
      authorize_url("https://oauth.posthog.com/oauth/authorize/")
      token_url("https://oauth.posthog.com/oauth/token/")
      callback_path("/integrations/posthog/oauth/callback")
      token_field(:access_token)
      refresh_token_field(:refresh_token)
      setup(:oauth2_authorization_code)
      credential_fields([:access_token, :refresh_token, :base_url, :project_id])
      lease_fields([:access_token, :base_url, :project_id])

      scopes([
        "query:read",
        "person:read",
        "insight:read",
        "feature_flag:read",
        "feature_flag:write",
        "project:read"
      ])

      default_scopes([
        "query:read",
        "person:read",
        "insight:read",
        "feature_flag:read",
        "project:read"
      ])

      optional_scopes(["feature_flag:write"])

      pkce?(true)
      refresh?(true)
      revoke?(true)
    end
  end
end
