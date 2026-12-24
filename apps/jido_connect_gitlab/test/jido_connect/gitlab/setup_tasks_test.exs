defmodule Jido.Connect.GitLab.SetupTasksTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias Mix.Tasks.Jido.Connect.Gitlab.App.{Create, Manifest}
  alias Mix.Tasks.Jido.Connect.Gitlab.Ngrok

  @moduletag :tmp_dir
  @args ["--url", "https://demo.test", "--gitlab-url", "https://gitlab.test/"]

  setup %{tmp_dir: dir} do
    original = for key <- ~w(PATH GITLAB_BASE_URL NGROK_AUTHTOKEN), do: {key, System.get_env(key)}
    System.put_env("PATH", dir)
    System.delete_env("GITLAB_BASE_URL")
    System.delete_env("NGROK_AUTHTOKEN")

    on_exit(fn ->
      for {key, value} <- original do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end
    end)
  end

  test "the manifest keeps the instance, name and selected scopes in the admin command", %{
    tmp_dir: dir
  } do
    File.cd!(dir, fn ->
      output =
        capture_io(fn ->
          Manifest.run(@args ++ ["--name", "Test Team", "--scopes", "read_api, read_user"])
        end)

      assert output =~ "https://gitlab.test/-/user_settings/applications"
      assert output =~ "GITLAB_BASE_URL=https://gitlab.test"
      assert output =~ "dev/demo"

      assert output =~
               "mix jido.connect.gitlab.app.create --url 'https://demo.test' --gitlab-url 'https://gitlab.test' --name 'Test Team' --scopes 'read_api,read_user'"

      settings = File.read!(".secrets/gitlab-app-manifest.json") |> Jason.decode!()
      assert settings["scopes"] == ["read_api", "read_user"]
    end)
  end

  test "creation uses glab and keeps both credential files private across manifest runs", %{
    tmp_dir: dir
  } do
    File.cd!(dir, fn ->
      executable("glab", ~S"""
      printf '%s\n' "$@" > arguments
      printf '%s' '{"application_id":"fake-id","secret":"fake-value"}'
      """)

      File.write!(".env.example", "OTHER=keep\nGITLAB_BASE_URL=https://gitlab.com\n")

      output = capture_io(fn -> Create.run(@args ++ ["--name", "Team"]) end)
      refute output =~ "fake-value"
      assert output =~ "dev/demo"

      assert File.read!("arguments") |> String.split("\n", trim: true) == [
               "api",
               "--hostname",
               "gitlab.test",
               "-X",
               "POST",
               "applications",
               "--raw-field",
               "name=Team",
               "--raw-field",
               "redirect_uri=https://demo.test/integrations/gitlab/oauth/callback",
               "--raw-field",
               "scopes=read_api",
               "--field",
               "confidential=true"
             ]

      assert File.read!(".env") =~ "OTHER=keep\nGITLAB_BASE_URL=https://gitlab.test\n"
      assert File.read!(".env") =~ "GITLAB_CLIENT_ID=fake-id\n"
      assert File.read!(".env") =~ "GITLAB_CLIENT_SECRET=fake-value\n"

      capture_io(fn -> Manifest.run(@args) end)
      assert Jason.decode!(File.read!(".secrets/gitlab-app.json"))["secret"] == "fake-value"

      for path <- [".env", ".secrets/gitlab-app.json"] do
        assert Bitwise.band(File.stat!(path).mode, 0o777) == 0o600
      end
    end)
  end

  test "glab failures and malformed responses do not disclose data or change credentials", %{
    tmp_dir: dir
  } do
    File.cd!(dir, fn ->
      File.write!(".env", "OTHER=keep\n")

      for script <- [
            "echo private-marker >&2; exit 1",
            "echo private-marker",
            ~s(echo '{"secret":"private-marker"}')
          ] do
        executable("glab", script)
        error = assert_raise Mix.Error, fn -> Create.run(@args) end
        refute Exception.message(error) =~ "private-marker"
        assert File.read!(".env") == "OTHER=keep\n"
        refute File.exists?(".secrets/gitlab-app.json")
      end
    end)
  end

  test "GitLab.com uses the manual flow with read-only scopes", %{tmp_dir: dir} do
    File.cd!(dir, fn ->
      output = capture_io(fn -> Manifest.run(["--url", "https://demo.test"]) end)
      assert output =~ "https://gitlab.com/-/user_settings/applications"
      assert output =~ "Scopes:        read_api\n"
      refute output =~ "mix jido.connect.gitlab.app.create"
      refute File.exists?(".env")
    end)
  end

  test "the CLI must not drop an instance path or port", %{tmp_dir: dir} do
    File.cd!(dir, fn ->
      executable("glab", "echo called > unexpected")

      for url <- ["https://gitlab.com", "https://gitlab.test/group", "https://gitlab.test:8443"] do
        assert_raise Mix.Error, ~r/manifest/, fn ->
          Create.run(["--url", "https://demo.test", "--gitlab-url", url])
        end
      end

      refute File.exists?("unexpected")
    end)
  end

  test "the tunnel shows example routes for the host application", %{tmp_dir: dir} do
    File.cd!(dir, fn ->
      executable("ngrok", "echo url=https://demo.test; exit 17")

      output =
        capture_io(fn ->
          assert_raise Mix.Error, ~r/status 17/, fn -> Ngrok.run(["--port", "4001"]) end
        end)

      assert output =~ "dev/demo"
      assert output =~ "https://demo.test/integrations/gitlab/oauth/callback"
      assert output =~ "https://demo.test/integrations/gitlab/webhook"
    end)
  end

  defp executable(name, script) do
    File.write!(name, "#!/bin/sh\n" <> script <> "\n")
    File.chmod!(name, 0o700)
  end
end
