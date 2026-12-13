defmodule Mix.Tasks.Jido.Connect.Gitlab.App.Manifest do
  @moduledoc """
  Generates GitLab OAuth application settings for local demos.

      mix jido.connect.gitlab.app.manifest
      mix jido.connect.gitlab.app.manifest --url https://example.ngrok-free.app --open
      mix jido.connect.gitlab.app.manifest --gitlab-url https://gitlab.example.com

  GitLab has no manifest registration flow, so this writes the settings to
  `.secrets/gitlab-app.json` and prints the values to paste into the GitLab
  "Applications" page. Admins of a self-managed instance can instead run
  `mix jido.connect.gitlab.app.create` to create the app through the API.

  If `--url` is omitted, the task uses `JIDO_GITLAB_PUBLIC_URL`,
  `JIDO_PUBLIC_URL`, or a running ngrok HTTPS tunnel. `--gitlab-url`
  defaults to `GITLAB_BASE_URL` or `https://gitlab.com`.
  """

  use Mix.Task

  alias Jido.Connect.Dev.PublicUrl
  alias Jido.Connect.GitLab.AppManifest

  @shortdoc "Generates GitLab OAuth application settings"

  @impl Mix.Task
  def run(args) do
    {opts, _argv, invalid} =
      OptionParser.parse(args,
        strict: [
          gitlab_url: :string,
          name: :string,
          open: :boolean,
          output: :string,
          scopes: :string,
          url: :string
        ]
      )

    if invalid != [] do
      Mix.raise("invalid options: #{inspect(invalid)}")
    end

    base_url = PublicUrl.resolve!(opts, ["JIDO_GITLAB_PUBLIC_URL", "JIDO_PUBLIC_URL"])
    gitlab_url = gitlab_url(opts)
    manifest = AppManifest.build(base_url, manifest_opts(opts))
    settings_url = AppManifest.settings_url(gitlab_url)
    output = Keyword.get(opts, :output, ".secrets/gitlab-app.json")

    File.mkdir_p!(Path.dirname(output))
    File.write!(output, Jason.encode!(manifest, pretty: true))

    Mix.shell().info("""
    Wrote #{output}

    GitLab OAuth application:
    Name:          #{manifest.name}
    Public URL:    #{base_url}
    Redirect URI:  #{manifest.redirect_uri}
    Scopes:        #{Enum.join(manifest.scopes, ", ")}
    Confidential:  #{manifest.confidential}
    Webhook URL:   #{manifest.webhook_url}

    Create the application here and paste the values above:
    #{settings_url}

    Then copy these into .env:
    GITLAB_CLIENT_ID=
    GITLAB_CLIENT_SECRET=

    Instance admins can create it via the API instead:
    mix jido.connect.gitlab.app.create --url #{base_url}
    """)

    if Keyword.get(opts, :open, false), do: System.cmd("open", [settings_url])
    :ok
  end

  @doc false
  def gitlab_url(opts) do
    (opts[:gitlab_url] || System.get_env("GITLAB_BASE_URL") || AppManifest.default_base_url())
    |> String.trim_trailing("/")
  end

  @doc false
  def manifest_opts(opts) do
    opts
    |> Keyword.take([:name, :scopes])
    |> Keyword.update(
      :scopes,
      AppManifest.default_scopes(),
      &String.split(&1, ~r/[\s,]+/, trim: true)
    )
  end
end
