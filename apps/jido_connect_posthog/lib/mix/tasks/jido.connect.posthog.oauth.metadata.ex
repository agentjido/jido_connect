defmodule Mix.Tasks.Jido.Connect.Posthog.Oauth.Metadata do
  @moduledoc """
  Generates a PostHog OAuth Client ID Metadata Document (CIMD).

      mix jido.connect.posthog.oauth.metadata
      mix jido.connect.posthog.oauth.metadata --url https://example.ngrok-free.app
      mix jido.connect.posthog.oauth.metadata --name "Acme Agents" --logo-uri https://acme.test/logo.png
      mix jido.connect.posthog.oauth.metadata --scopes query:read,insight:read --redirect-uri http://localhost/callback

  The document must be served at its own `client_id` URL
  (`<url>/integrations/posthog/oauth/client-metadata.json`) over HTTPS.

  If `--url` is omitted, the task uses `JIDO_POSTHOG_PUBLIC_URL`,
  `JIDO_PUBLIC_URL`, or a running ngrok HTTPS tunnel from
  `http://127.0.0.1:4040/api/tunnels`.
  """

  use Mix.Task

  alias Jido.Connect.Dev.PublicUrl
  alias Jido.Connect.PostHog.ClientMetadata

  @shortdoc "Generates a PostHog OAuth client metadata document"

  @impl Mix.Task
  def run(args) do
    {opts, _argv, invalid} =
      OptionParser.parse(args,
        strict: [
          logo_uri: :string,
          name: :string,
          optional_scopes: :string,
          output: :string,
          redirect_uri: :keep,
          scopes: :string,
          url: :string
        ]
      )

    if invalid != [] do
      Mix.raise("invalid options: #{inspect(invalid)}")
    end

    base_url = PublicUrl.resolve!(opts, ["JIDO_POSTHOG_PUBLIC_URL", "JIDO_PUBLIC_URL"])

    metadata =
      ClientMetadata.build(
        base_url,
        [
          client_name: Keyword.get(opts, :name, "Jido Connect"),
          logo_uri: Keyword.get(opts, :logo_uri),
          redirect_uris: Keyword.get_values(opts, :redirect_uri)
        ] ++ scope_opts(opts)
      )

    output = Keyword.get(opts, :output, ".secrets/posthog-client-metadata.json")

    File.mkdir_p!(Path.dirname(output))
    File.write!(output, ClientMetadata.to_json(metadata) <> "\n")

    print_summary(base_url, metadata, output)
  end

  defp scope_opts(opts) do
    for key <- [:scopes, :optional_scopes], value = Keyword.get(opts, key) do
      {key, String.split(value, ",", trim: true)}
    end
  end

  defp print_summary(base_url, metadata, output) do
    Mix.shell().info("""
    Wrote #{output}

    PostHog OAuth client metadata (CIMD):
    Name:             #{metadata["client_name"]}
    Public URL:       #{base_url}
    Client ID URL:    #{metadata["client_id"]}
    Redirect URIs:    #{Enum.join(metadata["redirect_uris"], ", ")}
    Scopes:           #{Enum.join(metadata["com.posthog.scopes"], " ")}
    Optional scopes:  #{Enum.join(metadata["com.posthog.optional_scopes"], " ")}

    Serve this file at the Client ID URL over HTTPS with:
    cache-control: #{ClientMetadata.cache_control()}

    For example, in a Phoenix controller:

        conn
        |> put_resp_header("cache-control", Jido.Connect.PostHog.ClientMetadata.cache_control())
        |> json(Jido.Connect.PostHog.ClientMetadata.build(MyAppWeb.Endpoint.url()))

    Then set in .env (CIMD clients have no secret; leave POSTHOG_CLIENT_SECRET unset):
    POSTHOG_CLIENT_ID=#{metadata["client_id"]}

    CIMD clients must pass the user's region (region: :us | :eu) to
    Jido.Connect.PostHog.OAuth calls.
    """)
  end
end
