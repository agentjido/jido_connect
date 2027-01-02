defmodule Jido.Connect.Zot.Actions.Images do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  actions do
    action :inspect_image do
      id("zot.image.inspect")
      resource(:image)
      verb(:get)
      data_classification(:workspace_content)
      label("Inspect Zot image")

      description(
        "Read an image manifest/config or a multi-platform index without downloading layers."
      )

      handler(Jido.Connect.Zot.Handlers.Actions.InspectImage)
      effect(:read)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      input do
        field(:repository, :string, required?: true, min_length: 1, max_length: 255)
        field(:reference, :string, default: "latest", min_length: 1, max_length: 128)
      end

      output do
        field(:digest, :string, required?: true)
        field(:media_type, :string, required?: true)
        field(:manifest, :map, required?: true)
        field(:config, :map, required?: true)
        field(:platforms, {:array, :map}, required?: true)
        field(:platforms_truncated, :integer)
      end
    end

    action :push_image do
      id("zot.image.push")
      resource(:image)
      verb(:upload)
      data_classification(:workspace_content)
      label("Push OCI image to Zot")
      description("Stream a host-mapped OCI image layout into a registry repository and tag.")
      handler(Jido.Connect.Zot.Handlers.Actions.PushImage)
      effect(:external_write, confirmation: :required_for_ai)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      input do
        field(:repository, :string, required?: true, min_length: 1, max_length: 255)
        field(:tag, :string, required?: true, min_length: 1, max_length: 128)
        field(:source_ref, :string, required?: true, min_length: 1, max_length: 255)
        field(:expected_digest, :string, required?: true, min_length: 71, max_length: 71)
        field(:source_tag, :string, min_length: 1, max_length: 255)
      end

      output do
        field(:digest, :string, required?: true)
        field(:media_type, :string, required?: true)
        field(:repository, :string, required?: true)
        field(:tag, :string, required?: true)
        field(:uploaded_blobs, :integer, required?: true)
        field(:skipped_blobs, :integer, required?: true)
      end
    end
  end
end
