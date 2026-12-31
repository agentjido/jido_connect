defmodule JidoConnectCore.MixProject do
  use Mix.Project

  def project do
    [
      app: :jido_connect,
      version: "0.9.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      description: description(),
      package: package(),
      docs: docs(),
      source_url: "https://github.com/agentjido/jido_connect",
      test_coverage: test_coverage(),
      test_ignore_filters: [~r/test\/support\//],
      deps: deps(),
      aliases: aliases()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {Jido.Connect.Application, []},
      extra_applications: [:logger],
      env: [jido_connect_providers: [Jido.Connect.MCP]]
    ]
  end

  def cli do
    [
      preferred_envs: [
        q: :test,
        quality: :test
      ]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:jido, "== 3.0.0-beta.3"},
      {:arbor_mcp, "== 2.0.0-rc.10"},
      {:jsv, "~> 0.28.1"},
      # Keep JSV callers on a release fixed for CVE-2026-117678.
      {:idna, "~> 8.0"},
      {:ex_doc, "~> 0.40", only: :docs, runtime: false},
      {:jason, "~> 1.4"},
      {:req, "~> 0.6"},
      {:sourceror, "~> 1.12", only: [:dev, :test], runtime: false},
      {:splode, "~> 0.3.0"},
      {:spark, "~> 2.7"},
      {:telemetry, "~> 1.3"},
      {:zoi, "0.20.1", override: true},
      {:plumbline, "1.0.0-rc.3", only: plumbline_envs(), runtime: false}
    ]
  end

  # Plumbline requires Elixir 1.20. Keep the dependency in the lock on older versions.
  defp plumbline_envs do
    if Version.match?(System.version(), "~> 1.20"), do: [:dev, :test], else: []
  end

  defp aliases do
    [
      q: ["quality"],
      quality: [
        "format --check-formatted",
        "compile --warnings-as-errors",
        "test --cover"
      ]
    ]
  end

  defp description do
    "Spark DSL and runtime contracts for compiling integration packages into Jido actions, sensors, and plugins."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/agentjido/jido_connect",
        "Docs" => "https://hexdocs.pm/jido_connect"
      },
      files: ~w(lib guides mix.exs README.md LICENSE CHANGELOG.md usage-rules.md)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: [
        "README.md",
        "guides/mcp_bridge.md",
        "guides/authoring_connector.md",
        "usage-rules.md",
        "CHANGELOG.md"
      ],
      groups_for_extras: [
        Guides: ~r/guides\/.*/
      ],
      groups_for_modules: [
        "Connector DSL": [
          Jido.Connect,
          Jido.Connect.Spec,
          Jido.Connect.ActionSpec,
          Jido.Connect.TriggerSpec,
          Jido.Connect.AuthProfile,
          Jido.Connect.Field,
          Jido.Connect.NamedSchema,
          Jido.Connect.Data,
          Jido.Connect.Scope,
          Jido.Connect.ScopeRequirements,
          Jido.Connect.ConnectorCapability,
          Jido.Connect.Taxonomy
        ],
        Runtime: [
          Jido.Connect.Run,
          Jido.Connect.PreparedAction,
          Jido.Connect.ActionPreview,
          Jido.Connect.Polling,
          Jido.Connect.Event,
          Jido.Connect.Http,
          Jido.Connect.ProviderResponse,
          Jido.Connect.Provider,
          Jido.Connect.Provider.Transport
        ],
        "Connections and Credentials": [
          Jido.Connect.Connection,
          Jido.Connect.ConnectionSelector,
          Jido.Connect.Context,
          Jido.Connect.CredentialLease,
          Jido.Connect.CredentialResolver,
          Jido.Connect.OAuth,
          Jido.Connect.AccountSetup,
          Jido.Connect.AccountSetup.BrowserFlow,
          Jido.Connect.AccountSetup.Credential,
          Jido.Connect.AccountSetup.DeviceFlow
        ],
        "Authorization and Policy": [
          Jido.Connect.Authorization,
          Jido.Connect.ExecutionAuthorization,
          Jido.Connect.Policy,
          Jido.Connect.PolicyRequirement,
          Jido.Connect.Security,
          Jido.Connect.Sanitizer
        ],
        Webhooks: [
          Jido.Connect.Webhook,
          Jido.Connect.WebhookDelivery
        ],
        Catalog: [
          ~r/^Jido\.Connect\.Catalog/,
          Jido.Connect.AI.CatalogToolSource
        ],
        "Jido Integration": [
          ~r/^Jido\.Connect\.Jido\./,
          Jido.Connect.Plugin,
          Jido.Connect.Sensor
        ],
        MCP: [
          ~r/^Jido\.Connect\.MCP/
        ],
        "Errors and Telemetry": [
          ~r/^Jido\.Connect\.Error/,
          Jido.Connect.Telemetry
        ],
        Development: [
          ~r/^Jido\.Connect\.Dev\./,
          ~r/^Mix\.Tasks\./
        ]
      ],
      source_ref: "main"
    ]
  end

  defp test_coverage do
    [
      summary: [threshold: 80],
      ignore_modules: [
        ~r/^Jido\.Connect\.Dsl(\.|$)/,
        ~r/^Jido\.Connect\.Dev\./,
        ~r/^Jido\.Connect\.Error\.(Auth|Config|Execution|Internal|Invalid|Provider)$/,
        ~r/^Mix\.Tasks\./
      ]
    ]
  end
end
