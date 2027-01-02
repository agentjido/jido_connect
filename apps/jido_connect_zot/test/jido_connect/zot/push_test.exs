defmodule Jido.Connect.Zot.PushTest do
  use ExUnit.Case, async: false
  import Jido.Connect.Zot.TestFixtures
  alias Jido.Connect.Zot.Handlers.Actions.PushImage

  @moduletag :tmp_dir
  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:jido_connect_zot, :req_options, plug: {Req.Test, __MODULE__})
    on_exit(fn -> Application.delete_env(:jido_connect_zot, :req_options) end)
  end

  test "uploads absent blobs and publishes child manifests before tagging the root once", %{
    tmp_dir: root
  } do
    f = layout!(root, true)
    parent = self()

    Req.Test.stub(__MODULE__, fn conn ->
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Basic cm9ib3Q6dGVzdC1rZXk="]

      case conn.method do
        "HEAD" ->
          Plug.Conn.send_resp(conn, 404, "")

        "POST" ->
          assert conn.request_path == "/v2/team/app/blobs/uploads/"

          conn
          |> Plug.Conn.put_resp_header(
            "location",
            "/v2/team/app/blobs/uploads/upload-id?_state=opaque%2Bstate&part=1&part=2"
          )
          |> Plug.Conn.send_resp(202, "")

        "PUT" ->
          if String.contains?(conn.request_path, "/blobs/uploads/") do
            query = URI.decode_query(conn.query_string)
            assert query["_state"] == "opaque+state"
            assert String.starts_with?(conn.query_string, "_state=opaque%2Bstate&part=1&part=2&")
            body = Req.Test.raw_body(conn)

            assert query["digest"] ==
                     "sha256:" <> Base.encode16(:crypto.hash(:sha256, body), case: :lower)

            assert Plug.Conn.get_req_header(conn, "content-length") == [
                     to_string(byte_size(body))
                   ]

            send(parent, {:blob, query["digest"]})
            Plug.Conn.send_resp(conn, 201, "")
          else
            send(parent, {:manifest, conn.request_path, Jason.decode!(Req.Test.raw_body(conn))})
            Plug.Conn.send_resp(conn, 201, "")
          end
      end
    end)

    rt = runtime(%{zot_sources: %{"build" => root}})

    assert {:ok, %{digest: digest, uploaded_blobs: 3, skipped_blobs: 0}} =
             PushImage.run(
               %{
                 source_ref: "build",
                 expected_digest: f.descriptor["digest"],
                 repository: "team/app",
                 tag: "v1"
               },
               rt
             )

    assert digest == f.descriptor["digest"]
    assert_receive {:blob, _}
    assert_receive {:blob, _}
    child_path = "/v2/team/app/manifests/" <> f.image["digest"]
    other_path = "/v2/team/app/manifests/" <> f.other_image["digest"]
    index_path = "/v2/team/app/manifests/" <> f.descriptor["digest"]
    assert_receive {:blob, _}
    assert_receive {:manifest, ^child_path, %{"config" => _}}
    assert_receive {:manifest, ^other_path, %{"config" => _}}
    assert_receive {:manifest, "/v2/team/app/manifests/v1", %{"manifests" => _}}
    refute_received {:manifest, ^index_path, _}
  end

  test "skips blobs already present", %{tmp_dir: root} do
    f = layout!(root)

    Req.Test.stub(__MODULE__, fn conn ->
      case conn.method do
        "HEAD" -> Plug.Conn.send_resp(conn, 200, "")
        "PUT" -> Plug.Conn.send_resp(conn, 201, "")
      end
    end)

    assert {:ok, %{digest: digest, uploaded_blobs: 0, skipped_blobs: 2}} =
             PushImage.run(
               %{
                 source_ref: "build",
                 expected_digest: f.descriptor["digest"],
                 repository: "team/app",
                 tag: "latest"
               },
               runtime(%{zot_sources: %{"build" => root}})
             )

    assert digest == f.image["digest"]
  end

  test "does not report unrelated argument errors as unreadable sources", %{tmp_dir: root} do
    f = layout!(root)
    Application.put_env(:jido_connect_zot, :req_options, not_a_req_option: true)

    assert_raise ArgumentError, fn ->
      PushImage.run(
        %{
          source_ref: "build",
          expected_digest: f.descriptor["digest"],
          repository: "team/app",
          tag: "v1"
        },
        runtime(%{zot_sources: %{"build" => root}})
      )
    end
  end

  test "reports a source removed after validation as unreadable", %{tmp_dir: root} do
    f = layout!(root)

    Req.Test.stub(__MODULE__, fn conn ->
      case conn.method do
        "HEAD" ->
          File.rm!(blob_path(root, f.config))
          File.rm!(blob_path(root, f.layer))
          Plug.Conn.send_resp(conn, 404, "")

        "POST" ->
          conn
          |> Plug.Conn.put_resp_header("location", "/v2/team/app/blobs/uploads/upload-id")
          |> Plug.Conn.send_resp(202, "")
      end
    end)

    assert {:error, %{reason: :invalid_oci_layout, subject: :source_ref}} =
             PushImage.run(
               %{
                 source_ref: "build",
                 expected_digest: f.descriptor["digest"],
                 repository: "team/app",
                 tag: "v1"
               },
               runtime(%{zot_sources: %{"build" => root}})
             )
  end

  test "requires host-mapped sources and validates everything before upload", %{tmp_dir: root} do
    f = layout!(root)

    input = %{
      source_ref: root,
      expected_digest: f.descriptor["digest"],
      repository: "team/app",
      tag: "v1"
    }

    assert {:error, _} = PushImage.run(input, runtime())
    rt = runtime(%{zot_sources: %{"build" => root}})
    assert {:error, _} = PushImage.run(%{input | source_ref: "build", tag: "../oops"}, rt)
    File.write!(blob_path(root, f.layer), "corrupt")
    assert {:error, _} = PushImage.run(%{input | source_ref: "build"}, rt)
  end

  test "refuses foreign, downgraded and unexpected upload locations", %{tmp_dir: root} do
    f = layout!(root)

    for location <- [
          "https://evil.example/upload",
          "http://registry.example/v2/team/app/blobs/uploads/id",
          "/v2/other/blobs/uploads/id",
          "//evil.example/upload",
          "/v2/team/app/blobs/uploads/../manifests/latest"
        ] do
      Req.Test.stub(__MODULE__, fn conn ->
        case conn.method do
          "HEAD" ->
            Plug.Conn.send_resp(conn, 404, "")

          "POST" ->
            conn
            |> Plug.Conn.put_resp_header("location", location)
            |> Plug.Conn.send_resp(202, "")
        end
      end)

      assert {:error, _} =
               PushImage.run(
                 %{
                   source_ref: "build",
                   expected_digest: f.descriptor["digest"],
                   repository: "team/app",
                   tag: "v1"
                 },
                 runtime(%{zot_sources: %{"build" => root}})
               )
    end
  end

  test "stops on authentication failure instead of retrying or publishing", %{tmp_dir: root} do
    f = layout!(root)
    Req.Test.expect(__MODULE__, fn conn -> Plug.Conn.send_resp(conn, 401, "test-key") end)

    assert {:error, %{status: 401} = error} =
             PushImage.run(
               %{
                 source_ref: "build",
                 expected_digest: f.descriptor["digest"],
                 repository: "team/app",
                 tag: "v1"
               },
               runtime(%{zot_sources: %{"build" => root}})
             )

    refute inspect(error) =~ "test-key"
  end

  test "checks expiry again between upload requests", %{tmp_dir: root} do
    f = layout!(root)
    l = %{lease() | expires_at: DateTime.add(DateTime.utc_now(), 1)}

    Req.Test.expect(__MODULE__, fn conn ->
      # Waiting on a deadline at the HTTP boundary simulates a slow provider call.
      delay = max(DateTime.diff(l.expires_at, DateTime.utc_now(), :millisecond) + 10, 0)

      receive do
      after
        delay -> :ok
      end

      Plug.Conn.send_resp(conn, 404, "")
    end)

    rt = runtime(%{zot_sources: %{"build" => root}}) |> Map.put(:credential_lease, l)

    assert {:error, %{reason: :credential_lease_expired}} =
             PushImage.run(
               %{
                 source_ref: "build",
                 expected_digest: f.descriptor["digest"],
                 repository: "team/app",
                 tag: "v1"
               },
               rt
             )
  end

  test "rejects a changed source digest before sending any request", %{tmp_dir: root} do
    layout!(root)
    Req.Test.stub(__MODULE__, fn _ -> flunk("a changed source must not reach the registry") end)

    assert {:error, %{reason: :source_digest_mismatch}} =
             PushImage.run(
               %{
                 source_ref: "build",
                 repository: "team/app",
                 tag: "v1",
                 expected_digest: "sha256:" <> String.duplicate("0", 64)
               },
               runtime(%{zot_sources: %{"build" => root}})
             )
  end

  test "publishes the originally verified manifest when its source file changes mid-push", %{
    tmp_dir: root
  } do
    f = layout!(root)
    verified = File.read!(blob_path(root, f.image))
    changed = f.manifest |> Map.put("annotations", %{"changed" => "true"}) |> Jason.encode!()
    parent = self()

    Req.Test.stub(__MODULE__, fn conn ->
      case conn.method do
        "HEAD" ->
          File.write!(blob_path(root, f.image), changed)
          Plug.Conn.send_resp(conn, 200, "")

        "PUT" ->
          assert conn.request_path == "/v2/team/app/manifests/v1"
          send(parent, {:tagged, Req.Test.raw_body(conn)})
          Plug.Conn.send_resp(conn, 201, "")
      end
    end)

    assert {:ok, _} =
             PushImage.run(
               %{
                 source_ref: "build",
                 repository: "team/app",
                 tag: "v1",
                 expected_digest: f.image["digest"]
               },
               runtime(%{zot_sources: %{"build" => root}})
             )

    assert File.read!(blob_path(root, f.image)) == changed
    assert_received {:tagged, ^verified}
  end

  test "prepares without HTTP and requires host approval before generated upload", %{
    tmp_dir: root
  } do
    f = layout!(root)

    input = %{
      source_ref: "build",
      repository: "team/app",
      tag: "v1",
      expected_digest: f.image["digest"]
    }

    context = %{context(%{zot_sources: %{"build" => root}}) | actor: %{id: "agent", type: :agent}}
    opts = [context: context, credential_lease: lease(), policy: fn _, _, _, _ -> :ok end]
    assert {:ok, prepared} = Jido.Connect.prepare(Jido.Connect.Zot, "zot.image.push", input, opts)

    assert {:error, %{reason: :execution_authorization_required}} =
             Jido.Connect.commit(Jido.Connect.Zot, prepared, input, opts)

    Req.Test.stub(__MODULE__, fn conn ->
      case conn.method do
        "HEAD" -> Plug.Conn.send_resp(conn, 200, "")
        "PUT" -> Plug.Conn.send_resp(conn, 201, "")
      end
    end)

    opts =
      Keyword.merge(opts,
        execution_authorization: %{prepared_id: prepared.id},
        authorization_validator: fn evidence, snapshot, _ ->
          evidence.prepared_id == snapshot.id
        end
      )

    assert {:ok, %{digest: digest}} = Jido.Connect.commit(Jido.Connect.Zot, prepared, input, opts)
    assert digest == f.image["digest"]
  end

  test "a registry origin change after approval sends no HTTP request", %{tmp_dir: root} do
    f = layout!(root)

    input = %{
      source_ref: "build",
      repository: "team/app",
      tag: "v1",
      expected_digest: f.image["digest"]
    }

    context = %{context(%{zot_sources: %{"build" => root}}) | actor: %{id: "agent", type: :agent}}
    approved = lease()
    opts = [context: context, credential_lease: approved, policy: fn _, _, _, _ -> :ok end]

    assert {:ok, prepared} = Jido.Connect.prepare(Jido.Connect.Zot, "zot.image.push", input, opts)

    approval = [
      execution_authorization: %{prepared_id: prepared.id},
      authorization_validator: fn evidence, snapshot, _ -> evidence.prepared_id == snapshot.id end
    ]

    parent = self()

    Req.Test.stub(__MODULE__, fn conn ->
      send(parent, {:http, conn.method, conn.request_path})
      Plug.Conn.send_resp(conn, 201, "")
    end)

    moved = %{approved | fields: Map.put(approved.fields, :base_url, "https://other.example")}

    assert {:error, %{reason: :registry_origin_mismatch}} =
             Jido.Connect.commit(
               Jido.Connect.Zot,
               prepared,
               input,
               opts |> Keyword.merge(approval) |> Keyword.put(:credential_lease, moved)
             )

    rebound = %{connection() | metadata: %{base_url: "https://other.example"}}

    assert {:error, %{reason: :prepared_action_stale}} =
             Jido.Connect.commit(
               Jido.Connect.Zot,
               prepared,
               input,
               opts
               |> Keyword.merge(approval)
               |> Keyword.merge(
                 context: %{context | connection: rebound},
                 credential_lease: %{moved | connection_id: rebound.id}
               )
             )

    refute_received {:http, _, _}
  end
end
