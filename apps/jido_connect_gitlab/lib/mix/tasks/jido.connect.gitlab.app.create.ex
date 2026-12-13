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
  alias Jido.Connect.GitLab.{AppManifest, Instance}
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
    gitlab_url = Instance.base_url!(opts[:gitlab_url])
    env_path = Keyword.get(opts, :env, ".env")
    secrets_dir = Keyword.get(opts, :secrets_dir, ".secrets")
    manifest = AppManifest.build(base_url, ManifestTask.manifest_opts(opts))

    app = create_application!(gitlab_url, manifest)

    File.mkdir_p!(secrets_dir)
    json_path = Path.join(secrets_dir, "gitlab-app.json")
    write_private!(json_path, Jason.encode!(app, pretty: true))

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

    Load the environment file in your host application.
    Implement the example routes in your host. The dev/demo app does not serve them.
    """)
  end

  defp create_application!(gitlab_url, manifest) do
    host =
      Instance.glab_host(gitlab_url) ||
        Mix.raise(
          "Use `mix jido.connect.gitlab.app.manifest` for GitLab.com or an instance with a path or custom port."
        )

    fields =
      manifest
      |> AppManifest.api_fields()
      |> Enum.flat_map(fn
        {"confidential", value} -> ["--field", "confidential=#{value}"]
        {key, value} -> ["--raw-field", "#{key}=#{value}"]
      end)

    args = [
      "api",
      "--hostname",
      host,
      "-X",
      "POST",
      "applications" | fields
    ]

    case System.cmd("glab", args, stderr_to_stdout: true) do
      {output, 0} ->
        case Jason.decode(output) do
          {:ok, %{"application_id" => id, "secret" => secret} = app}
          when is_binary(id) and id != "" and is_binary(secret) and secret != "" ->
            app

          _ ->
            Mix.raise(
              "Invalid glab response. Check the instance for a new application before you retry."
            )
        end

      {_output, status} ->
        Mix.raise("""
        glab api failed with status #{status}.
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
          [key, _value] when is_map_key(updates, key) ->
            "#{key}=#{env_value(Map.fetch!(updates, key))}"

          _other ->
            line
        end
      end)

    present =
      MapSet.new(lines, fn line -> line |> String.split("=", parts: 2) |> hd() end)

    missing =
      for {key, value} <- updates,
          not MapSet.member?(present, key),
          do: "#{key}=#{env_value(value)}"

    lines =
      if missing == [], do: lines, else: lines ++ ["", "# GitLab OAuth application"] ++ missing

    write_private!(env_path, (lines |> Enum.join("\n") |> String.trim_trailing()) <> "\n")
  end

  defp env_value(value) do
    if Regex.match?(~r/\A[A-Za-z0-9._:\/-]+\z/, value) do
      value
    else
      "'" <> String.replace(value, "'", "'\\''") <> "'"
    end
  end

  # Stage the file in a private directory on the same filesystem. Readers
  # see the complete replacement only after its permissions are set.
  defp write_private!(path, contents) do
    suffix = :crypto.strong_rand_bytes(12) |> Base.url_encode64(padding: false)
    dir = Path.join(Path.dirname(path), ".gitlab-#{suffix}")
    tmp = Path.join(dir, ".env")
    File.mkdir!(dir)

    try do
      File.chmod!(dir, 0o700)
      File.touch!(tmp)
      File.chmod!(tmp, 0o600)
      File.write!(tmp, contents)
      File.rename!(tmp, path)
    after
      File.rm(tmp)
      File.rmdir(dir)
    end
  end
end
