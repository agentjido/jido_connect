defmodule Jido.Connect.PostHog.ClientMetadataTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error
  alias Jido.Connect.PostHog.ClientMetadata

  describe "build/2" do
    test "builds a PostHog CIMD document whose client_id is the served URL" do
      metadata = ClientMetadata.build("https://demo.test/")

      assert metadata == %{
               "client_id" => "https://demo.test/integrations/posthog/oauth/client-metadata.json",
               "client_name" => "Jido Connect",
               "redirect_uris" => ["https://demo.test/integrations/posthog/oauth/callback"],
               "token_endpoint_auth_method" => "none",
               "grant_types" => ["authorization_code", "refresh_token"],
               "response_types" => ["code"],
               "com.posthog.scopes" => [
                 "query:read",
                 "person:read",
                 "insight:read",
                 "feature_flag:read",
                 "project:read"
               ],
               "com.posthog.optional_scopes" => ["feature_flag:write"]
             }

      assert metadata["client_id"] ==
               "https://demo.test" <> ClientMetadata.metadata_path()
    end

    test "accepts name, logo, extra redirect URIs, and scope overrides" do
      metadata =
        ClientMetadata.build("https://demo.test",
          client_name: "Acme Agents",
          logo_uri: "https://demo.test/logo.png",
          client_uri: "https://demo.test",
          redirect_uris: ["http://localhost/callback", "http://127.0.0.1:4000/callback"],
          scopes: ["query:read", "openid"],
          optional_scopes: []
        )

      assert metadata["client_name"] == "Acme Agents"
      assert metadata["logo_uri"] == "https://demo.test/logo.png"
      assert metadata["client_uri"] == "https://demo.test"

      assert metadata["redirect_uris"] == [
               "https://demo.test/integrations/posthog/oauth/callback",
               "http://localhost/callback",
               "http://127.0.0.1:4000/callback"
             ]

      assert metadata["com.posthog.scopes"] == ["query:read", "openid"]
      assert metadata["com.posthog.optional_scopes"] == []
    end

    test "requires an https base URL" do
      assert_raise Error.ConfigError, ~r/must be an https:\/\/ URL/, fn ->
        ClientMetadata.build("http://localhost:4000")
      end
    end

    test "rejects non-loopback http redirect URIs" do
      assert_raise Error.ConfigError, ~r/redirect URIs must use https/, fn ->
        ClientMetadata.build("https://demo.test", redirect_uris: ["http://demo.test/callback"])
      end
    end

    test "rejects scopes the OAuth profile does not declare" do
      assert_raise Error.ConfigError, ~r/Unsupported PostHog OAuth scopes: events:read/, fn ->
        ClientMetadata.build("https://demo.test", scopes: ["events:read"])
      end
    end

    test "encodes JSON and recommends a cache-control header" do
      json = "https://demo.test" |> ClientMetadata.build() |> ClientMetadata.to_json()

      assert %{"token_endpoint_auth_method" => "none"} = Jason.decode!(json)
      assert ClientMetadata.cache_control() =~ "max-age="
    end
  end

  describe "registration_request/2" do
    test "builds an RFC 7591 client_secret_post registration body" do
      assert ClientMetadata.registration_request("http://localhost:4000", client_name: "Dev") ==
               %{
                 "client_name" => "Dev",
                 "redirect_uris" => ["http://localhost:4000/integrations/posthog/oauth/callback"],
                 "token_endpoint_auth_method" => "client_secret_post",
                 "grant_types" => ["authorization_code", "refresh_token"],
                 "response_types" => ["code"],
                 "scope" =>
                   "query:read person:read insight:read feature_flag:read project:read feature_flag:write"
               }
    end
  end
end
