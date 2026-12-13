defmodule Mix.Tasks.Jido.Connect.Gitlab.App.Create do
  @moduledoc """
  Creates a GitLab OAuth application through the API and writes `.env` credentials.

      mix jido.connect.gitlab.app.create
      mix jido.connect.gitlab.app.create --url https://example.ngrok-free.app
      mix jido.connect.gitlab.app.create --gitlab-url https://gitlab.example.com --env .env

  Uses `POST /api/v4/applications`, which requires an **instance administrator**
  token (typically a self-managed GitLab). On GitLab.com use
  `mix jido.connect.gitlab.app.manifest` and create the app in the UI.

  Requires `glab` to be installed and authenticated against the target host.
  """

  use Mix.Task

  alias Jido.Connect.Dev.PublicUrl
  alias Jido.Connect.GitLab.AppManifest
  alias Mix.Tasks.Jido.Connect.Gitlab.App.Manifest, as: ManifestTask

  @shortdoc "Creates a GitLab OAuth application via glab and writes .env credentials"

  @impl Mix.Task
  def run(args) do
    {opts, _argv, invalid} =
      OptionParser.parse(args,
        strict: [
          env: :string,
          gitlab_url: :string,
          name: :string,
          scopes: :string,
          secrets_dir: :string,
          url: :string
        ]
      )

    if invalid != [] do
      Mix.raise("invalid options: #{inspect(invalid)}")
    end

    unless System.find_executable("glab") do
      Mix.raise("glab was not found on PATH")
    end

    base_url = PublicUrl.resolve!(opts, ["JIDO_GITLAB_PUBLIC_URL", "JIDO_PUBLIC_URL"])
    gitlab_url = ManifestTask.gitlab_url(opts)
    env_path = Keyword.get(opts, :env, ".env")
    secrets_dir = Keyword.get(opts, :secrets_dir, ".secrets")
    manifest = AppManifest.build(base_url, ManifestTask.manifest_opts(opts))

    app = create_application!(gitlab_url, manifest)

    File.mkdir_p!(secrets_dir)
    json_path = Path.join(secrets_dir, "gitlab-app.json")
    File.write!(json_path, Jason.encode!(app, pretty: true))
    File.chmod!(json_path, 0o600)

    upsert_env!(env_path, %{
      "GITLAB_BASE_URL" => gitlab_url,
      "GITLAB_CLIENT_ID" => Map.fetch!(app, "application_id"),
      "GITLAB_CLIENT_SECRET" => Map.fetch!(app, "secret")
    })

    Mix.shell().info("""
    Created GitLab OAuth application #{inspect(manifest.name)}.

    Raw response:  #{json_path}
    Env file:      #{env_path}
    Redirect URI:  #{manifest.redirect_uri}
    Webhook URL:   #{manifest.webhook_url}

    Next:
    set -a && source #{env_path} && set +a
    """)
  end

  defp create_application!(gitlab_url, manifest) do
    fields =
      manifest
      |> AppManifest.api_fields()
      |> Enum.flat_map(fn {key, value} -> ["--raw-field", "#{key}=#{value}"] end)

    args = [
      "api",
      "--hostname",
      URI.parse(gitlab_url).host,
      "-X",
      "POST",
      "applications" | fields
    ]

    case System.cmd("glab", args, stderr_to_stdout: true) do
      {output, 0} ->
        Jason.decode!(output)

      {output, status} ->
        Mix.raise("""
        glab api failed with status #{status}:
        #{output}
        Creating applications via the API requires an instance admin token.
        Use `mix jido.connect.gitlab.app.manifest` to create one in the UI instead.
        """)
    end
  end

  @doc false
  def upsert_env!(env_path, updates) do
    existing =
      cond do
        File.exists?(env_path) -> File.read!(env_path)
        File.exists?(".env.example") -> File.read!(".env.example")
        true -> ""
      end

    lines =
      existing
      |> String.trim_trailing()
      |> String.split("\n", trim: false)
      |> Enum.map(fn line ->
        case String.split(line, "=", parts: 2) do
          [key, _value] when is_map_key(updates, key) -> "#{key}=#{Map.fetch!(updates, key)}"
          _other -> line
        end
      end)

    present =
      MapSet.new(lines, fn line -> line |> String.split("=", parts: 2) |> hd() end)

    missing =
      for {key, value} <- updates, not MapSet.member?(present, key), do: "#{key}=#{value}"

    lines =
      if missing == [], do: lines, else: lines ++ ["", "# GitLab OAuth application"] ++ missing

    File.write!(env_path, (lines |> Enum.join("\n") |> String.trim_trailing()) <> "\n")
  end
end
