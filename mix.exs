defmodule JidoConnect.MixProject do
  use Mix.Project

  def project do
    [
      apps_path: "apps",
      version: "0.9.0",
      start_permanent: Mix.env() == :prod,
      name: "Jido Connect",
      source_url: "https://github.com/agentjido/jido_connect",
      docs: docs(),
      deps: deps(),
      aliases: aliases(),
      # Umbrella apps share this PLT. Apps that define Mix tasks need :mix.
      dialyzer: [plt_add_apps: [:mix]]
    ]
  end

  def cli do
    [
      preferred_envs: [
        q: :test,
        "test.examples": :test,
        quality: :test
      ]
    ]
  end

  # Dependencies listed here are available only for this
  # project and cannot be accessed from applications inside
  # the apps folder.
  #
  # Run "mix help deps" for examples and options.
  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :docs, runtime: false}
    ]
  end

  defp aliases do
    [
      q: ["quality"],
      "test.examples": "run examples/test.exs",
      quality: [
        "compile --warnings-as-errors",
        "format --check-formatted",
        "test"
      ]
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: [
        "README.md",
        "CHANGELOG.md",
        "CONTRIBUTING.md",
        "LICENSE",
        "apps/jido_connect/usage-rules.md",
        "apps/jido_connect/guides/authoring_connector.md",
        "apps/jido_connect/guides/mcp_bridge.md",
        "docs/catalog_packs.md",
        "docs/jido_connect_ecosystem_migration.md",
        "docs/guides/authoring_integrations.md",
        "docs/guides/generated_jido_modules.md",
        "docs/reference/architecture.md",
        "docs/reference/host_owned_storage.md",
        "docs/providers/atlassian_trello_x_action_contracts.md",
        "docs/providers/github/github_auth.md",
        "docs/providers/github/github_webhooks.md",
        "docs/providers/github/github_end_to_end.md",
        "docs/providers/google/google_connector_conventions.md",
        "docs/providers/google/google_extension_patterns.md",
        "docs/providers/google/google_polling_checkpoints.md",
        "docs/providers/google/google_scope_audit.md",
        "docs/providers/notion_scope_matrix.md",
        "docs/providers/slack_auth.md",
        "docs/providers/zendesk_scope_matrix.md",
        "docs/releases/branch_support.md",
        "docs/releases/release_checklist.md"
      ],
      groups_for_extras: [
        Guides: ~r"/guides/",
        Reference: ~r"docs/reference/",
        Providers: ~r"docs/providers/",
        Releases: ~r"docs/releases/"
      ]
    ]
  end
end
