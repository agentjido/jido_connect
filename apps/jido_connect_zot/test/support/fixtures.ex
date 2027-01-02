defmodule Jido.Connect.Zot.TestFixtures do
  alias Jido.Connect.{Connection, Context, CredentialLease}

  def connection do
    Connection.new!(%{
      id: "zot-test",
      provider: :zot,
      profile: :api_key,
      tenant_id: "tenant",
      owner_type: :system,
      owner_id: "host",
      status: :connected,
      metadata: %{base_url: "https://registry.example"}
    })
  end

  def context(metadata \\ %{}) do
    Context.new!(%{
      tenant_id: "tenant",
      actor: %{id: "worker", type: :system},
      connection: connection(),
      metadata: metadata
    })
  end

  def lease(opts \\ []) do
    CredentialLease.from_connection!(
      Keyword.get(opts, :connection, connection()),
      %{base_url: "https://registry.example", username: "robot", api_key: "test-key"},
      expires_at: Keyword.get(opts, :expires_at, DateTime.add(DateTime.utc_now(), 300))
    )
  end

  def runtime(metadata \\ %{}) do
    lease = lease()
    %{credentials: lease.fields, credential_lease: lease, context: context(metadata)}
  end

  def invoke(id, input, opts \\ []) do
    Jido.Connect.invoke(
      Jido.Connect.Zot,
      id,
      input,
      Keyword.merge(
        [context: context(), credential_lease: lease(), policy: fn _, _, _, _ -> :ok end],
        opts
      )
    )
  end

  def layout!(root, multi \\ false) do
    File.mkdir_p!(Path.join(root, "blobs/sha256"))
    File.write!(Path.join(root, "oci-layout"), ~s({"imageLayoutVersion":"1.0.0"}))
    layer = blob!(root, "application/vnd.oci.image.layer.v1.tar", "layer-content")

    config =
      blob!(
        root,
        "application/vnd.oci.image.config.v1+json",
        ~s({"architecture":"amd64","os":"linux"})
      )

    manifest = %{
      "schemaVersion" => 2,
      "mediaType" => "application/vnd.oci.image.manifest.v1+json",
      "config" => config,
      "layers" => [layer]
    }

    image = blob!(root, manifest["mediaType"], Jason.encode!(manifest))

    {descriptor, other_image} =
      if multi do
        other_config =
          blob!(
            root,
            "application/vnd.oci.image.config.v1+json",
            ~s({"architecture":"arm64","os":"linux"})
          )

        other_manifest = Map.put(manifest, "config", other_config)
        other = blob!(root, manifest["mediaType"], Jason.encode!(other_manifest))

        index = %{
          "schemaVersion" => 2,
          "mediaType" => "application/vnd.oci.image.index.v1+json",
          "manifests" => [
            Map.put(image, "platform", %{"os" => "linux", "architecture" => "amd64"}),
            Map.put(other, "platform", %{"os" => "linux", "architecture" => "arm64"})
          ]
        }

        {blob!(root, index["mediaType"], Jason.encode!(index)), other}
      else
        {image, nil}
      end

    index = %{
      "schemaVersion" => 2,
      "manifests" => [
        Map.put(descriptor, "annotations", %{"org.opencontainers.image.ref.name" => "source"})
      ]
    }

    File.write!(Path.join(root, "index.json"), Jason.encode!(index))

    %{
      root: root,
      descriptor: descriptor,
      image: image,
      other_image: other_image,
      manifest: manifest,
      layer: layer,
      config: config
    }
  end

  def blob!(root, media_type, bytes) do
    hash = :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)
    File.write!(Path.join([root, "blobs", "sha256", hash]), bytes)
    %{"digest" => "sha256:" <> hash, "size" => byte_size(bytes), "mediaType" => media_type}
  end

  def blob_path(root, %{"digest" => "sha256:" <> hash}),
    do: Path.join([root, "blobs", "sha256", hash])
end
