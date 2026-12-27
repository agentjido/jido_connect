defmodule Jido.Connect.Zot.OciLayoutTest do
  use ExUnit.Case, async: true
  import Jido.Connect.Zot.TestFixtures
  alias Jido.Connect.Zot.OciLayout

  @moduletag :tmp_dir

  test "loads a verified content graph with config/layers before the manifest", %{tmp_dir: root} do
    f = layout!(root)
    assert {:ok, graph} = OciLayout.load(root, nil)
    assert graph.root.digest == f.descriptor["digest"]

    assert Enum.map(graph.blobs, & &1.digest) |> Enum.sort() ==
             Enum.sort([f.config["digest"], f.layer["digest"]])

    assert [%{digest: digest}] = graph.manifests
    assert digest == f.image["digest"]
  end

  test "selects an annotated source and rejects ambiguous or missing selections", %{tmp_dir: root} do
    layout!(root)
    path = Path.join(root, "index.json")
    index = Jason.decode!(File.read!(path))
    [d] = index["manifests"]

    File.write!(
      path,
      Jason.encode!(
        Map.put(index, "manifests", [
          d,
          put_in(d, ["annotations", "org.opencontainers.image.ref.name"], "other")
        ])
      )
    )

    assert {:error, _} = OciLayout.load(root, nil)
    assert {:ok, _} = OciLayout.load(root, "source")
    assert {:error, _} = OciLayout.load(root, "missing")
  end

  test "rejects missing, size-mismatched, corrupt and symlinked content", %{tmp_dir: root} do
    f = layout!(root)
    p = blob_path(root, f.layer)
    original = File.read!(p)
    File.write!(p, "wrong-content")
    assert {:error, _} = OciLayout.load(root, nil)
    File.write!(p, "short")
    assert {:error, _} = OciLayout.load(root, nil)
    File.rm!(p)
    assert {:error, _} = OciLayout.load(root, nil)
    target = Path.join(root, "external")
    File.write!(target, original)
    File.ln_s!(target, p)
    assert {:error, _} = OciLayout.load(root, nil)
  end

  test "orders multi-platform child manifests before the parent index", %{tmp_dir: root} do
    f = layout!(root, true)
    assert {:ok, graph} = OciLayout.load(root, nil)

    assert Enum.map(graph.manifests, & &1.digest) == [
             f.image["digest"],
             f.other_image["digest"],
             f.descriptor["digest"]
           ]
  end

  test "rejects unsupported layouts, unsafe digests and excessive metadata", %{tmp_dir: root} do
    f = layout!(root)
    File.write!(Path.join(root, "oci-layout"), ~s({"imageLayoutVersion":"2.0.0"}))
    assert {:error, _} = OciLayout.load(root, nil)
    File.write!(Path.join(root, "oci-layout"), ~s({"imageLayoutVersion":"1.0.0"}))

    File.write!(
      Path.join(root, "index.json"),
      Jason.encode!(%{
        "schemaVersion" => 2,
        "manifests" => [Map.put(f.descriptor, "digest", "sha256:../../etc/passwd")]
      })
    )

    assert {:error, _} = OciLayout.load(root, nil)
    File.write!(Path.join(root, "index.json"), String.duplicate(" ", 4_194_305))
    assert {:error, _} = OciLayout.load(root, nil)
  end

  test "normalizes malformed source annotations", %{tmp_dir: root} do
    f = layout!(root)

    for annotations <- ["bad", []] do
      descriptor = Map.put(f.descriptor, "annotations", annotations)

      File.write!(
        Path.join(root, "index.json"),
        Jason.encode!(%{"schemaVersion" => 2, "manifests" => [descriptor]})
      )

      assert {:error, %{reason: :invalid_oci_layout}} = OciLayout.load(root, "source")
    end
  end

  test "expands manifests even when their bytes were already referenced as a config blob", %{
    tmp_dir: root
  } do
    f = layout!(root, true)

    a =
      blob!(
        root,
        f.image["mediaType"],
        Jason.encode!(Map.put(f.manifest, "config", f.other_image))
      )

    index = %{
      "schemaVersion" => 2,
      "mediaType" => f.descriptor["mediaType"],
      "manifests" => [a, f.other_image]
    }

    parent = blob!(root, index["mediaType"], Jason.encode!(index))

    File.write!(
      Path.join(root, "index.json"),
      Jason.encode!(%{"schemaVersion" => 2, "manifests" => [parent]})
    )

    assert {:ok, graph} = OciLayout.load(root, nil)

    assert Enum.map(graph.manifests, & &1.digest) == [
             a["digest"],
             f.other_image["digest"],
             parent["digest"]
           ]

    other_manifest = Jason.decode!(File.read!(blob_path(root, f.other_image)))
    assert Enum.any?(graph.blobs, &(&1.digest == other_manifest["config"]["digest"]))
  end

  test "rejects an unapproved root digest before reading layout content", %{tmp_dir: root} do
    f = layout!(root)
    File.write!(blob_path(root, f.layer), "corrupt")
    unapproved = "sha256:" <> String.duplicate("0", 64)

    assert {:error, %{reason: :source_digest_mismatch, subject: :expected_digest}} =
             OciLayout.load(root, nil, unapproved)

    assert {:error, %{reason: :invalid_oci_layout}} =
             OciLayout.load(root, nil, f.descriptor["digest"])
  end

  test "counts repeated descriptors against the visit limit", %{tmp_dir: root} do
    f = layout!(root)

    assert {:ok, graph} = put_root!(root, f, List.duplicate(f.layer, 1000)) |> load_root(root)
    assert Enum.count(graph.blobs, &(&1.digest == f.layer["digest"])) == 1

    assert {:error, %{reason: :invalid_oci_layout}} =
             put_root!(root, f, List.duplicate(f.layer, 16_384)) |> load_root(root)
  end

  test "requires repeated descriptors to agree with the verified object", %{tmp_dir: root} do
    f = layout!(root)
    wrong_size = %{f.layer | "size" => f.layer["size"] + 1}

    assert {:error, %{reason: :invalid_oci_layout}} =
             put_root!(root, f, [f.layer, wrong_size]) |> load_root(root)

    other_type = %{f.layer | "mediaType" => "application/vnd.docker.image.rootfs.diff.tar"}
    assert {:ok, _} = put_root!(root, f, [f.layer, other_type]) |> load_root(root)

    docker_image = %{
      f.image
      | "mediaType" => "application/vnd.docker.distribution.manifest.v2+json"
    }

    index = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.index.v1+json",
      "manifests" => [f.image, docker_image]
    }

    descriptor = blob!(root, index["mediaType"], Jason.encode!(index))
    write_index!(root, descriptor)
    assert {:error, %{reason: :invalid_oci_layout}} = OciLayout.load(root, nil)
  end

  defp put_root!(root, f, layers) do
    manifest = Map.put(f.manifest, "layers", layers)
    descriptor = blob!(root, manifest["mediaType"], Jason.encode!(manifest))
    write_index!(root, descriptor)
    descriptor
  end

  defp load_root(descriptor, root), do: OciLayout.load(root, nil, descriptor["digest"])

  defp write_index!(root, descriptor) do
    File.write!(
      Path.join(root, "index.json"),
      Jason.encode!(%{"schemaVersion" => 2, "manifests" => [descriptor]})
    )
  end
end
