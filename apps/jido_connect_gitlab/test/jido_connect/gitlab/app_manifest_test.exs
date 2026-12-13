defmodule Jido.Connect.GitLab.AppManifestTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.GitLab.AppManifest
  alias Mix.Tasks.Jido.Connect.Gitlab.App.Create

  test "builds oauth application settings" do
    manifest = AppManifest.build("https://demo.ngrok-free.app/", name: "Jido Test")

    assert manifest.name == "Jido Test"

    assert manifest.redirect_uri ==
             "https://demo.ngrok-free.app/integrations/gitlab/oauth/callback"

    assert manifest.webhook_url == "https://demo.ngrok-free.app/integrations/gitlab/webhook"
    assert manifest.confidential
    assert manifest.scopes == ["read_api"]

    assert {"scopes", scopes} = List.keyfind(AppManifest.api_fields(manifest), "scopes", 0)
    assert scopes == Enum.join(manifest.scopes, " ")
  end

  test "settings url points at user applications page" do
    assert AppManifest.settings_url("https://gitlab.example.com/") ==
             "https://gitlab.example.com/-/user_settings/applications"
  end

  @tag :tmp_dir
  test "upsert_env! replaces existing keys and appends missing ones", %{tmp_dir: dir} do
    path = Path.join(dir, ".env")
    File.write!(path, "FOO=1\nGITLAB_CLIENT_ID=old\n")

    Create.upsert_env!(path, %{"GITLAB_CLIENT_ID" => "new", "GITLAB_CLIENT_SECRET" => "s"})

    assert File.read!(path) ==
             "FOO=1\nGITLAB_CLIENT_ID=new\n\n# GitLab OAuth application\nGITLAB_CLIENT_SECRET=s\n"

    assert Bitwise.band(File.stat!(path).mode, 0o777) == 0o600
  end
end
