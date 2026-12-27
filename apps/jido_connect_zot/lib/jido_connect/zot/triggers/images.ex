defmodule Jido.Connect.Zot.Triggers.Images do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  triggers do
    webhook :image_updated do
      id("zot.image.updated")
      resource(:image)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Image updated")
      description("Receive native Zot image.updated CloudEvents from an HTTP sink.")

      verification(%{
        kind: :zot_cloud_event,
        authentication: [:basic, :bearer],
        specversion: "1.0"
      })

      dedupe(%{key: [:source, :event_id]})
      handler(Jido.Connect.Zot.Handlers.Triggers.ImageUpdatedWebhook)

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

    webhook :image_deleted do
      id("zot.image.deleted")
      resource(:image)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Image deleted")
      description("Receive native Zot image.deleted CloudEvents from an HTTP sink.")

      verification(%{
        kind: :zot_cloud_event,
        authentication: [:basic, :bearer],
        specversion: "1.0"
      })

      dedupe(%{key: [:source, :event_id]})
      handler(Jido.Connect.Zot.Handlers.Triggers.ImageDeletedWebhook)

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

    webhook :image_lint_failed do
      id("zot.image.lint_failed")
      resource(:image)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Image lint failed")
      description("Receive native Zot image.lint_failed CloudEvents from an HTTP sink.")

      verification(%{
        kind: :zot_cloud_event,
        authentication: [:basic, :bearer],
        specversion: "1.0"
      })

      dedupe(%{key: [:source, :event_id]})
      handler(Jido.Connect.Zot.Handlers.Triggers.ImageLintFailedWebhook)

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
