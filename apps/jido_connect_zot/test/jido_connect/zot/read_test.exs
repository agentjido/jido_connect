defmodule Jido.Connect.Zot.ReadTest do
  use ExUnit.Case, async: false
  import Jido.Connect.Zot.TestFixtures
  alias Jido.Connect.Zot

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_zot, :req_options, plug: {Req.Test, __MODULE__})
    on_exit(fn -> Application.delete_env(:jido_connect_zot, :req_options) end)
  end

  test "discovers the five actions with API-key auth and a guarded write" do
    assert Code.ensure_loaded?(Zot)
    spec = Zot.integration()

    assert Enum.sort(Enum.map(spec.actions, & &1.id)) ==
             ~w(zot.image.inspect zot.image.push zot.registry.ping zot.repository.list zot.tag.list)

    assert [%{id: :api_key, kind: :api_key, lease_fields: fields}] = spec.auth_profiles
    assert fields == [:base_url, :username, :api_key]
    push = Enum.find(spec.actions, &(&1.id == "zot.image.push"))
    assert push.risk == :external_write
    assert push.confirmation == :required_for_ai
    assert push.host_policy_required?
    assert Enum.all?(spec.actions, & &1.host_policy_required?)
    [readonly, upload] = Zot.catalog_packs()
    refute "zot.image.push" in readonly.allowed_tools
    assert "zot.image.push" in upload.allowed_tools
    assert Code.ensure_loaded?(Zot.Actions.PushImage)
  end

  test "declares metadata reads, optional string cursors and bounded string inputs" do
    actions = Map.new(Zot.integration().actions, &{&1.id, &1})

    field = fn id, section, name ->
      Enum.find(Map.fetch!(actions[id], section), &(&1.name == name))
    end

    for id <- ~w(zot.registry.ping zot.repository.list zot.tag.list) do
      assert actions[id].data_classification == :workspace_metadata
    end

    for id <- ~w(zot.image.inspect zot.image.push) do
      assert actions[id].data_classification == :workspace_content
    end

    for id <- ~w(zot.repository.list zot.tag.list) do
      cursor = field.(id, :output, :next_last)
      assert cursor.type == :string
      refute cursor.required?
      assert field.(id, :input, :last).max_length == 255
    end

    for id <- ~w(zot.tag.list zot.image.inspect zot.image.push) do
      repository = field.(id, :input, :repository)
      assert {repository.min_length, repository.max_length} == {1, 255}
    end

    assert field.("zot.image.inspect", :input, :reference).max_length == 128
    assert field.("zot.image.push", :input, :tag).max_length == 128
    digest = field.("zot.image.push", :input, :expected_digest)
    assert {digest.min_length, digest.max_length} == {71, 71}
    assert field.("zot.image.push", :input, :source_ref).max_length == 255
    assert field.("zot.image.push", :input, :source_tag).max_length == 255
  end

  test "rejects oversized string input before HTTP" do
    assert {:error, _} = invoke("zot.tag.list", %{repository: String.duplicate("a", 256)})
    assert {:error, _} = invoke("zot.repository.list", %{last: String.duplicate("a", 256)})
  end

  test "pings using a username and API key as Basic credentials" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v2/"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Basic cm9ib3Q6dGVzdC1rZXk="]
      Plug.Conn.send_resp(conn, 200, "")
    end)

    assert {:ok, %{reachable: true}} = invoke("zot.registry.ping", %{})
  end

  test "lists one bounded repository/tag page with a continuation cursor" do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v2/_catalog"
      assert URI.decode_query(conn.query_string) == %{"n" => "2", "last" => "a/app"}
      Req.Test.json(conn, %{"repositories" => ["b/app", "c/app"]})
    end)

    assert {:ok, %{repositories: ["b/app", "c/app"], next_last: "c/app"}} =
             invoke("zot.repository.list", %{limit: 2, last: "a/app"})

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v2/team/app/tags/list"
      Req.Test.json(conn, %{"name" => "team/app", "tags" => nil})
    end)

    assert {:ok, %{tags: []} = last_page} = invoke("zot.tag.list", %{repository: "team/app"})
    refute Map.has_key?(last_page, :next_last)
  end

  test "inspects a manifest and config without returning binary layers" do
    cfg = ~s({"architecture":"amd64","os":"linux","password":"private-config"})
    digest = "sha256:" <> Base.encode16(:crypto.hash(:sha256, cfg), case: :lower)

    manifest = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.manifest.v1+json",
      "config" => %{"digest" => digest, "size" => byte_size(cfg)},
      "layers" => []
    }

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v2/team/app/manifests/latest"

      assert Plug.Conn.get_req_header(conn, "accept") |> hd() =~
               "application/vnd.oci.image.index.v1+json"

      Req.Test.json(conn, manifest)
    end)

    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.request_path == "/v2/team/app/blobs/" <> digest
      Plug.Conn.send_resp(conn, 200, cfg)
    end)

    assert {:ok,
            %{
              manifest: ^manifest,
              config: %{"architecture" => "amd64", "os" => "linux"} = config,
              digest: "sha256:" <> _
            }} =
             invoke("zot.image.inspect", %{repository: "team/app", reference: "latest"})

    refute Map.has_key?(config, "password")
  end

  test "returns an allowlisted config without environment values or build commands" do
    cfg =
      Jason.encode!(%{
        "architecture" => "amd64",
        "os" => "linux",
        "created" => "2026-12-01T10:00:00Z",
        "config" => %{
          "User" => "app",
          "Env" => ["DB_PASSWORD=hunter2", "PATH=/usr/bin", 42],
          "Cmd" => ["serve"],
          "ExposedPorts" => %{"8080/tcp" => %{}},
          "Labels" => %{"org.opencontainers.image.version" => "1.2.3"},
          "OnBuild" => ["RUN echo private-onbuild"]
        },
        "container_config" => %{"Env" => ["API_KEY=private-container"]},
        "rootfs" => %{"type" => "layers", "diff_ids" => ["sha256:" <> String.duplicate("a", 64)]},
        "history" => [
          %{
            "created" => "2026-12-01T10:00:00Z",
            "created_by" => "RUN TOKEN=private-history ./build",
            "comment" => "private-comment",
            "empty_layer" => true
          }
        ]
      })

    digest = "sha256:" <> Base.encode16(:crypto.hash(:sha256, cfg), case: :lower)

    manifest = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.manifest.v1+json",
      "config" => %{"digest" => digest, "size" => byte_size(cfg)},
      "layers" => []
    }

    Req.Test.expect(__MODULE__, &Req.Test.json(&1, manifest))
    Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 200, cfg))

    assert {:ok, %{config: config}} =
             invoke("zot.image.inspect", %{repository: "team/app", reference: "latest"})

    assert config == %{
             "architecture" => "amd64",
             "os" => "linux",
             "created" => "2026-12-01T10:00:00Z",
             "config" => %{
               "User" => "app",
               "Env" => ["DB_PASSWORD=[redacted]", "PATH=[redacted]"],
               "Cmd" => ["serve"],
               "ExposedPorts" => %{"8080/tcp" => %{}},
               "Labels" => %{"org.opencontainers.image.version" => "1.2.3"}
             },
             "rootfs" => %{
               "type" => "layers",
               "diff_ids" => ["sha256:" <> String.duplicate("a", 64)]
             },
             "history" => [%{"created" => "2026-12-01T10:00:00Z", "empty_layer" => true}]
           }

    refute inspect(config) =~ "private"
    refute inspect(config) =~ "hunter2"
  end

  test "rejects malformed repository/tag paths and pagination before HTTP" do
    for repository <- ["../admin", "a//b", "UPPER", "a?x=1", "a/%2e%2e"] do
      assert {:error, _} = invoke("zot.tag.list", %{repository: repository})
    end

    assert {:error, _} =
             invoke("zot.image.inspect", %{repository: "team/app", reference: "../other"})

    assert {:error, _} = invoke("zot.repository.list", %{limit: 0})
    assert {:error, _} = invoke("zot.repository.list", %{limit: 1001})
  end

  test "requires host policy and a live, bound lease before sending HTTP" do
    assert {:error, %{reason: :policy_denied}} = invoke("zot.registry.ping", %{}, policy: nil)

    assert {:error, _} =
             invoke("zot.registry.ping", %{},
               credential_lease: lease(expires_at: DateTime.add(DateTime.utc_now(), -1))
             )

    assert {:error, _} =
             invoke("zot.registry.ping", %{},
               credential_lease: %{lease() | connection_id: "other"}
             )
  end

  test "rejects invalid credential destinations and missing keys" do
    for url <- [
          "http://registry.example",
          "https://user:pass@registry.example",
          "https://registry.example?x=y"
        ] do
      l = lease()
      l = %{l | fields: Map.put(l.fields, :base_url, url)}
      assert {:error, _} = invoke("zot.registry.ping", %{}, credential_lease: l)
    end

    l = %{lease() | fields: %{base_url: "https://registry.example", username: "robot"}}
    assert {:error, _} = invoke("zot.registry.ping", %{}, credential_lease: l)
  end

  test "does not follow redirects or expose provider response secrets" do
    Req.Test.expect(__MODULE__, fn conn ->
      conn
      |> Plug.Conn.put_resp_header("location", "https://foreign.example/v2/")
      |> Plug.Conn.send_resp(302, "test-key")
    end)

    assert {:error, error} = invoke("zot.registry.ping", %{})
    refute inspect(error) =~ "test-key"

    Req.Test.expect(__MODULE__, fn conn ->
      Req.Test.json(Plug.Conn.put_status(conn, 401), %{"message" => "test-key"})
    end)

    assert {:error, %{status: 401} = error} = invoke("zot.registry.ping", %{})
    refute inspect(error) =~ "test-key"
  end

  test "inspects OCI manifests with an omitted optional mediaType using Content-Type" do
    body =
      ~s({"schemaVersion":2,"manifests":[{"digest":"sha256:abc","platform":{"os":"linux","architecture":"arm64"}}]})

    Req.Test.expect(__MODULE__, fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/vnd.oci.image.index.v1+json")
      |> Plug.Conn.send_resp(200, body)
    end)

    assert {:ok,
            %{
              media_type: "application/vnd.oci.image.index.v1+json",
              config: %{},
              platforms: [%{"platform" => %{"architecture" => "arm64"}}]
            }} =
             invoke("zot.image.inspect", %{repository: "team/app"})
  end

  test "rejects malformed or oversized provider metadata" do
    Req.Test.expect(__MODULE__, fn conn -> Plug.Conn.send_resp(conn, 200, "not-json") end)
    assert {:error, %{reason: :invalid_response}} = invoke("zot.repository.list", %{})

    Req.Test.expect(__MODULE__, fn conn ->
      Plug.Conn.send_resp(conn, 200, String.duplicate("x", 4_194_305))
    end)

    assert {:error, %{reason: :invalid_response}} = invoke("zot.repository.list", %{})
  end

  test "omits embedded descriptor data that would expose the raw config" do
    cfg =
      Jason.encode!(%{
        "architecture" => "amd64",
        "os" => "linux",
        "config" => %{"Env" => ["DB_PASSWORD=private-env"]},
        "history" => [%{"created_by" => "RUN TOKEN=private-history ./build"}]
      })

    digest = "sha256:" <> Base.encode16(:crypto.hash(:sha256, cfg), case: :lower)
    layer = %{"digest" => "sha256:" <> String.duplicate("b", 64), "size" => 3}

    manifest = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.manifest.v1+json",
      "config" => %{"digest" => digest, "size" => byte_size(cfg), "data" => Base.encode64(cfg)},
      "layers" => [Map.put(layer, "data", Base.encode64("abc"))],
      "subject" => %{"digest" => digest, "size" => 1, "data" => Base.encode64(cfg)}
    }

    Req.Test.expect(__MODULE__, &Req.Test.json(&1, manifest))
    Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 200, cfg))

    assert {:ok, result} = invoke("zot.image.inspect", %{repository: "team/app"})

    assert result.manifest["config"] == %{"digest" => digest, "size" => byte_size(cfg)}
    assert result.manifest["layers"] == [layer]
    refute Map.has_key?(result.manifest["subject"], "data")
    encoded = Jason.encode!(result)
    refute encoded =~ "private"
    refute encoded =~ Base.encode64(cfg)
  end

  test "omits embedded data from index descriptors" do
    child = %{"digest" => "sha256:" <> String.duplicate("c", 64), "size" => 2}

    index = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.index.v1+json",
      "manifests" => [Map.put(child, "data", Base.encode64("{}"))]
    }

    Req.Test.expect(__MODULE__, &Req.Test.json(&1, index))

    assert {:ok, %{manifest: %{"manifests" => [^child]}}} =
             invoke("zot.image.inspect", %{repository: "team/app"})
  end

  test "bounds platforms at 1000 descriptors and reports the omitted count" do
    for {count, omitted} <- [{1000, nil}, {1001, 1}] do
      descriptors =
        for n <- 1..count do
          %{
            "digest" => "sha256:" <> String.pad_leading(Integer.to_string(n), 64, "0"),
            "size" => 1,
            "platform" => %{"os" => "linux", "architecture" => "arch#{n}"}
          }
        end

      index = %{
        "schemaVersion" => 2,
        "mediaType" => "application/vnd.oci.image.index.v1+json",
        "manifests" => descriptors
      }

      Req.Test.expect(__MODULE__, &Req.Test.json(&1, index))

      assert {:ok, result} = invoke("zot.image.inspect", %{repository: "team/app"})
      assert length(result.platforms) == 1000
      assert Enum.all?(result.platforms, &is_map/1)
      assert Map.get(result, :platforms_truncated) == omitted
    end
  end

  test "truncated multibyte annotations stay valid UTF-8 and JSON-encodable" do
    cfg = ~s({"architecture":"amd64","os":"linux"})
    digest = "sha256:" <> Base.encode16(:crypto.hash(:sha256, cfg), case: :lower)

    manifest = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.manifest.v1+json",
      "config" => %{"digest" => digest, "size" => byte_size(cfg)},
      "layers" => [],
      "annotations" => %{"description" => String.duplicate("a", 4095) <> "é"}
    }

    Req.Test.expect(__MODULE__, &Req.Test.json(&1, manifest))
    Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 200, cfg))

    assert {:ok, result} = invoke("zot.image.inspect", %{repository: "team/app"})
    assert String.valid?(result.manifest["annotations"]["description"])
    assert {:ok, _} = Jason.encode(result)
  end

  test "requires the lease origin to match the origin bound to the connection" do
    unbound = %{connection() | metadata: %{}}

    assert {:error, %{reason: :registry_origin_unbound}} =
             invoke("zot.registry.ping", %{},
               context: %{context() | connection: unbound},
               credential_lease: lease(connection: unbound)
             )

    other = %{lease() | fields: Map.put(lease().fields, :base_url, "https://other.example")}

    assert {:error, %{reason: :registry_origin_mismatch}} =
             invoke("zot.registry.ping", %{}, credential_lease: other)

    for url <- ["https://REGISTRY.example/", "https://registry.example:443"] do
      Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 200, "{}"))
      l = %{lease() | fields: Map.put(lease().fields, :base_url, url)}
      assert {:ok, _} = invoke("zot.registry.ping", %{}, credential_lease: l)
    end
  end
end
