defmodule Jido.Connect.Zot.Actions.Registry do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  actions do
    action :ping_registry do
      id("zot.registry.ping")
      resource(:registry)
      verb(:get)
      data_classification(:workspace_metadata)
      label("Ping Zot registry")
      description("Check the registry API using the connection's API key.")
      handler(Jido.Connect.Zot.Handlers.Actions.PingRegistry)
      effect(:read)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      output do
        field(:reachable, :boolean, required?: true)
      end
    end
  end
end
