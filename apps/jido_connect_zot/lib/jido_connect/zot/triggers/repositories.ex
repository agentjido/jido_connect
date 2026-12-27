defmodule Jido.Connect.Zot.Triggers.Repositories do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  triggers do
    webhook :repository_created do
      id("zot.repository.created")
      resource(:repository)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Repository created")
      description("Receive native Zot repository.created CloudEvents from an HTTP sink.")

      verification(%{
        kind: :zot_cloud_event,
        authentication: [:basic, :bearer],
        specversion: "1.0"
      })

      dedupe(%{key: [:source, :event_id]})
      handler(Jido.Connect.Zot.Handlers.Triggers.RepositoryCreatedWebhook)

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
