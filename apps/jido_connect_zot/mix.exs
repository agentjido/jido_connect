defmodule JidoConnectZot.MixProject do
  use Mix.Project

  def project do
    [
      app: :jido_connect_zot,
      version: "0.8.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      description: "Basic Zot OCI registry connector for Jido Connect.",
      source_url: "https://github.com/agentjido/jido_connect",
      package: [licenses: ["MIT"], files: ~w(lib mix.exs README.md CHANGELOG.md LICENSE)],
      docs: [main: "readme", extras: ["README.md", "CHANGELOG.md"]],
      test_ignore_filters: [~r/test\/support\//],
      test_coverage: [summary: [threshold: 80]],
      deps: [
        jido_connect_dep(),
        {:req, "~> 0.6"},
        {:jason, "~> 1.4"},
        {:plug, "~> 1.20", only: :test}
      ]
    ]
  end

  def application do
    [extra_applications: [:logger, :crypto], env: [jido_connect_providers: [Jido.Connect.Zot]]]
  end

  defp jido_connect_dep do
    if Enum.any?(System.argv(), &(&1 in ["hex.build", "hex.publish"])) do
      {:jido_connect, "~> 0.8"}
    else
      {:jido_connect, in_umbrella: true}
    end
  end
end
