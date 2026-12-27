defmodule Jido.Connect.Zot.Triggers.Scans do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  triggers do
    webhook :image_scanned do
      id("zot.image.scanned")
      resource(:image)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Image scanned")
      description("Receive native Zot image.scanned CloudEvents from an HTTP sink.")

      verification(%{
        kind: :zot_cloud_event,
        authentication: [:basic, :bearer],
        specversion: "1.0"
      })

      dedupe(%{key: [:source, :event_id]})
      handler(Jido.Connect.Zot.Handlers.Triggers.ImageScannedWebhook)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      signal do
        field(:event, :string)
        field(:source, :string)
        field(:event_id, :string)
        field(:time, :string)
        field(:repository, :string)
        field(:reference, :string)
        field(:digest, :string)
        field(:media_type, :string)
        field(:actor, :map)
        field(:request, :map)
        field(:summary, :map)
        field(:delivery, :map)
      end
    end
  end
end
