defmodule Mix.Tasks.Jido.Connect.Gitlab.App.Manifest do
  @moduledoc """
  Generates GitLab OAuth application settings for your host application.
  Implement the callback and webhook in your host. The dev/demo app
  does not serve these routes.

      mix jido.connect.gitlab.app.manifest
      mix jido.connect.gitlab.app.manifest --url https://example.ngrok-free.app --open
      mix jido.connect.gitlab.app.manifest --gitlab-url https://gitlab.example.com

  GitLab has no manifest registration flow, so this writes the settings to
  `.secrets/gitlab-app-manifest.json` and prints the values to paste into the GitLab
  "Applications" page. Admins of a self-managed instance can instead run
  `mix jido.connect.gitlab.app.create` to create the app through the API.

  If `--url` is omitted, the task uses `JIDO_GITLAB_PUBLIC_URL`,
  `JIDO_PUBLIC_URL`, or a running ngrok HTTPS tunnel. `--gitlab-url`
  defaults to `GITLAB_BASE_URL` or `https://gitlab.com`.
  """

  use Mix.Task

  alias Jido.Connect.Dev.PublicUrl
  alias Jido.Connect.GitLab.{AppManifest, Instance}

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
    gitlab_url = Instance.base_url!(opts[:gitlab_url])
    manifest = AppManifest.build(base_url, manifest_opts(opts))
    settings_url = AppManifest.settings_url(gitlab_url)
    output = Keyword.get(opts, :output, ".secrets/gitlab-app-manifest.json")

    File.mkdir_p!(Path.dirname(output))
    File.write!(output, Jason.encode!(manifest, pretty: true))

    Mix.shell().info("""
    Wrote #{output}

    Implement the example routes in your host. The dev/demo app does not serve them.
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
    GITLAB_BASE_URL=#{gitlab_url}
    GITLAB_CLIENT_ID=
    GITLAB_CLIENT_SECRET=

    #{admin_hint(base_url, gitlab_url, manifest)}
    """)

    if Keyword.get(opts, :open, false), do: System.cmd("open", [settings_url])
    :ok
  end

  defp admin_hint(base_url, gitlab_url, manifest) do
    if Instance.glab_host(gitlab_url) do
      args = [
        {"--url", base_url},
        {"--gitlab-url", gitlab_url},
        {"--name", manifest.name},
        {"--scopes", Enum.join(manifest.scopes, ",")}
      ]

      flags =
        Enum.map_join(args, " ", fn {flag, value} ->
          flag <> " '" <> String.replace(value, "'", "'\\''") <> "'"
        end)

      "Instance admins can also run:\nmix jido.connect.gitlab.app.create " <> flags
    else
      "Use the GitLab Applications page for this instance."
    end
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
