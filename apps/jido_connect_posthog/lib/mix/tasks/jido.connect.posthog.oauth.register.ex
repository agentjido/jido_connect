defmodule Mix.Tasks.Jido.Connect.Posthog.Oauth.Register do
  @moduledoc """
  Registers a PostHog OAuth client with Dynamic Client Registration (RFC 7591).

      mix jido.connect.posthog.oauth.register
      mix jido.connect.posthog.oauth.register --url https://example.ngrok-free.app
      mix jido.connect.posthog.oauth.register --region eu --name "Acme Agents"
      mix jido.connect.posthog.oauth.register --base-url https://posthog.example.com

  By default the client is registered through `https://oauth.posthog.com`,
  which registers it in both PostHog Cloud regions. Pass `--region us|eu` to
  register with one region, or `--base-url` for self-hosted PostHog.

  Writes the raw registration response and a `.env` fragment with
  `POSTHOG_CLIENT_ID` / `POSTHOG_CLIENT_SECRET` under `--secrets-dir`
  (default `.secrets`). The client secret is never printed.

  If `--url` is omitted, the task uses `JIDO_POSTHOG_PUBLIC_URL`,
  `JIDO_PUBLIC_URL`, or a running ngrok HTTPS tunnel from
  `http://127.0.0.1:4040/api/tunnels`.
  """

  use Mix.Task

  alias Jido.Connect.Dev.PublicUrl
  alias Jido.Connect.PostHog.{ClientMetadata, OAuth}

  @shortdoc "Registers a PostHog OAuth client with dynamic client registration"

  @impl Mix.Task
  def run(args) do
    {opts, _argv, invalid} =
      OptionParser.parse(args,
        strict: [
          base_url: :string,
          logo_uri: :string,
          name: :string,
          redirect_uri: :keep,
          region: :string,
          scopes: :string,
          secrets_dir: :string,
          url: :string
        ]
      )

    if invalid != [] do
      Mix.raise("invalid options: #{inspect(invalid)}")
    end

    {:ok, _apps} = Application.ensure_all_started(:req)

    public_url = PublicUrl.resolve!(opts, ["JIDO_POSTHOG_PUBLIC_URL", "JIDO_PUBLIC_URL"])

    request =
      ClientMetadata.registration_request(
        public_url,
        [
          client_name: Keyword.get(opts, :name, "Jido Connect"),
          logo_uri: Keyword.get(opts, :logo_uri),
          redirect_uris: Keyword.get_values(opts, :redirect_uri)
        ] ++ scope_opts(opts)
      )

    server_opts = Keyword.take(opts, [:base_url, :region])

    registration =
      case OAuth.register_client(request, server_opts) do
        {:ok, registration} ->
          registration

        {:error, error} ->
          Mix.raise("PostHog client registration failed: #{Exception.message(error)}")
      end

    secrets_dir = Keyword.get(opts, :secrets_dir, ".secrets")
    json_path = Path.join(secrets_dir, "posthog-client-registration.json")
    env_path = Path.join(secrets_dir, "posthog-oauth.env")

    ensure_secrets_dir!(secrets_dir)
    write_secret!(json_path, Jason.encode!(registration.raw, pretty: true) <> "\n")
    write_secret!(env_path, env_file(registration, server_opts))

    Mix.shell().info("""
    Wrote #{json_path}
    Wrote #{env_path}

    PostHog OAuth client (DCR):
    Authorization server: #{OAuth.server_url(server_opts)}
    Client ID:            #{registration.client_id}
    Client secret:        written to #{env_path}
    Redirect URIs:        #{Enum.join(request["redirect_uris"], ", ")}
    Scopes:               #{request["scope"]}

    Copy the values from #{env_path} into .env.
    """)
  end

  defp scope_opts(opts) do
    case Keyword.get(opts, :scopes) do
      nil -> []
      value -> [scopes: String.split(value, ",", trim: true), optional_scopes: []]
    end
  end

  defp env_file(registration, server_opts) do
    [
      {"POSTHOG_CLIENT_ID", registration.client_id},
      {"POSTHOG_CLIENT_SECRET", registration.client_secret},
      {"POSTHOG_OAUTH_REGION", Keyword.get(server_opts, :region)},
      {"POSTHOG_OAUTH_BASE_URL", Keyword.get(server_opts, :base_url)}
    ]
    |> Enum.reject(fn {_key, value} -> value in [nil, ""] end)
    |> Enum.map_join("", fn {key, value} -> "#{key}=#{value}\n" end)
  end

  # A directory created here is private to the current user. Existing
  # directories (for example a shared --secrets-dir) keep their permissions.
  defp ensure_secrets_dir!(dir) do
    unless File.dir?(dir) do
      File.mkdir_p!(dir)
      File.chmod!(dir, 0o700)
    end
  end

  # The secret is only written once the (still empty) file is 0600, then
  # renamed into place, so the secret never sits in a world-readable file.
  defp write_secret!(path, contents) do
    tmp_path = path <> ".tmp"
    File.rm(tmp_path)
    File.write!(tmp_path, "", [:exclusive])
    File.chmod!(tmp_path, 0o600)
    File.write!(tmp_path, contents)
    File.rename!(tmp_path, path)
  end
end
