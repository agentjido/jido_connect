defmodule Mix.Tasks.Jido.Connect.Posthog.OauthTest do
  use ExUnit.Case, async: false

  alias Mix.Tasks.Jido.Connect.Posthog.Oauth.{Metadata, Register}

  @moduletag :tmp_dir

  setup do
    Mix.shell(Mix.Shell.Process)
    on_exit(fn -> Mix.shell(Mix.Shell.IO) end)
  end

  describe "jido.connect.posthog.oauth.metadata" do
    test "writes the CIMD document and prints setup instructions", %{tmp_dir: tmp_dir} do
      output = Path.join(tmp_dir, "nested/posthog-client-metadata.json")

      Metadata.run([
        "--url",
        "https://demo.test",
        "--name",
        "Acme Agents",
        "--scopes",
        "query:read,insight:read",
        "--redirect-uri",
        "http://localhost/callback",
        "--output",
        output
      ])

      metadata = output |> File.read!() |> Jason.decode!()

      assert metadata["client_id"] ==
               "https://demo.test/integrations/posthog/oauth/client-metadata.json"

      assert metadata["client_name"] == "Acme Agents"
      assert metadata["com.posthog.scopes"] == ["query:read", "insight:read"]
      assert metadata["com.posthog.optional_scopes"] == ["feature_flag:write"]
      assert "http://localhost/callback" in metadata["redirect_uris"]

      assert_received {:mix_shell, :info, [summary]}
      assert summary =~ "Wrote #{output}"

      assert summary =~
               "POSTHOG_CLIENT_ID=https://demo.test/integrations/posthog/oauth/client-metadata.json"

      assert summary =~ "cache-control: public, max-age="
    end

    test "writes custom optional scopes", %{tmp_dir: tmp_dir} do
      output = Path.join(tmp_dir, "metadata.json")

      Metadata.run([
        "--url",
        "https://demo.test",
        "--optional-scopes",
        "feature_flag:write",
        "--output",
        output
      ])

      metadata = output |> File.read!() |> Jason.decode!()
      assert metadata["com.posthog.optional_scopes"] == ["feature_flag:write"]
    end

    test "rejects unknown options" do
      assert_raise Mix.Error, ~r/invalid options/, fn ->
        Metadata.run(["--url", "https://demo.test", "--bogus", "1"])
      end
    end

    test "rejects scopes the OAuth profile does not declare", %{tmp_dir: tmp_dir} do
      assert_raise Jido.Connect.Error.ConfigError, ~r/Unsupported PostHog OAuth scopes/, fn ->
        Metadata.run([
          "--url",
          "https://demo.test",
          "--scopes",
          "admin:write",
          "--output",
          Path.join(tmp_dir, "metadata.json")
        ])
      end
    end
  end

  describe "jido.connect.posthog.oauth.register" do
    setup do
      Application.put_env(:jido_connect_posthog, :posthog_oauth_req_options,
        plug: {Req.Test, __MODULE__}
      )

      on_exit(fn -> Application.delete_env(:jido_connect_posthog, :posthog_oauth_req_options) end)
    end

    setup {Req.Test, :verify_on_exit!}

    test "registers a client and writes secrets without printing them", %{tmp_dir: tmp_dir} do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "eu.posthog.com"
        assert conn.request_path == "/oauth/register/"
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        request = Jason.decode!(body)

        assert request["redirect_uris"] == [
                 "https://demo.test/integrations/posthog/oauth/callback"
               ]

        assert request["token_endpoint_auth_method"] == "client_secret_post"
        assert request["scope"] == "query:read"

        conn
        |> Plug.Conn.put_status(201)
        |> Req.Test.json(%{"client_id" => "dcr-client", "client_secret" => "super-secret"})
      end)

      Register.run([
        "--url",
        "https://demo.test",
        "--region",
        "eu",
        "--scopes",
        "query:read",
        "--secrets-dir",
        tmp_dir
      ])

      env_path = Path.join(tmp_dir, "posthog-oauth.env")

      assert File.read!(env_path) ==
               "POSTHOG_CLIENT_ID=dcr-client\nPOSTHOG_CLIENT_SECRET=super-secret\nPOSTHOG_OAUTH_REGION=eu\n"

      assert File.stat!(env_path).mode |> Bitwise.band(0o777) == 0o600

      assert %{"client_id" => "dcr-client"} =
               tmp_dir
               |> Path.join("posthog-client-registration.json")
               |> File.read!()
               |> Jason.decode!()

      assert_received {:mix_shell, :info, [summary]}
      assert summary =~ "Client ID:            dcr-client"
      assert summary =~ "Authorization server: https://eu.posthog.com"
      refute summary =~ "super-secret"
    end

    test "registers with a self-hosted base URL and extra redirect URIs", %{tmp_dir: tmp_dir} do
      secrets_dir = Path.join(tmp_dir, "new-secrets")

      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.host == "posthog.example.com"
        {:ok, body, conn} = Plug.Conn.read_body(conn)

        assert Jason.decode!(body)["redirect_uris"] == [
                 "https://demo.test/integrations/posthog/oauth/callback",
                 "https://demo.test/a",
                 "http://localhost:4000/b"
               ]

        Req.Test.json(conn, %{"client_id" => "dcr-client", "client_secret" => "super-secret"})
      end)

      Register.run([
        "--url",
        "https://demo.test",
        "--base-url",
        "https://posthog.example.com",
        "--redirect-uri",
        "https://demo.test/a",
        "--redirect-uri",
        "http://localhost:4000/b",
        "--secrets-dir",
        secrets_dir
      ])

      env = secrets_dir |> Path.join("posthog-oauth.env") |> File.read!()
      assert env =~ "POSTHOG_OAUTH_BASE_URL=https://posthog.example.com\n"
      refute env =~ "POSTHOG_OAUTH_REGION"

      assert File.stat!(secrets_dir).mode |> Bitwise.band(0o777) == 0o700
      refute File.exists?(Path.join(secrets_dir, "posthog-oauth.env.tmp"))
    end

    test "rejects unknown options" do
      assert_raise Mix.Error, ~r/invalid options/, fn ->
        Register.run(["--url", "https://demo.test", "--bogus", "1"])
      end
    end

    test "raises on transport errors", %{tmp_dir: tmp_dir} do
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

      assert_raise Mix.Error, ~r/PostHog client registration failed/, fn ->
        Register.run(["--url", "https://demo.test", "--secrets-dir", tmp_dir])
      end
    end

    test "raises on registration failures", %{tmp_dir: tmp_dir} do
      Req.Test.expect(__MODULE__, fn conn ->
        conn
        |> Plug.Conn.put_status(400)
        |> Req.Test.json(%{"error" => "invalid_redirect_uri"})
      end)

      assert_raise Mix.Error, ~r/PostHog client registration failed/, fn ->
        Register.run(["--url", "https://demo.test", "--secrets-dir", tmp_dir])
      end

      refute File.exists?(Path.join(tmp_dir, "posthog-oauth.env"))
    end
  end
end
