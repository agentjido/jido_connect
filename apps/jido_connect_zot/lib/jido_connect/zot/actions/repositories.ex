defmodule Jido.Connect.Zot.Actions.Repositories do
  @moduledoc false
  use Spark.Dsl.Fragment, of: Jido.Connect

  actions do
    action :list_repositories do
      id("zot.repository.list")
      resource(:repository)
      verb(:list)
      data_classification(:workspace_metadata)
      label("List Zot repositories")

      description(
        "Read one page of accessible repositories. Pass next_last as last for another page."
      )

      handler(Jido.Connect.Zot.Handlers.Actions.ListRepositories)
      effect(:read)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      input do
        field(:limit, :integer, default: 100, minimum: 1, maximum: 1000)
        field(:last, :string, max_length: 255)
      end

      output do
        field(:repositories, {:array, :string}, required?: true)
        field(:next_last, :string)
      end
    end

    action :list_tags do
      id("zot.tag.list")
      resource(:tag)
      verb(:list)
      data_classification(:workspace_metadata)
      label("List Zot tags")
      description("Read one page of tags for a repository.")
      handler(Jido.Connect.Zot.Handlers.Actions.ListTags)
      effect(:read)

      access do
        auth(:api_key)
        policies([:registry_access])
        host_policy_required?(true)
      end

      input do
        field(:repository, :string, required?: true, min_length: 1, max_length: 255)
        field(:limit, :integer, default: 100, minimum: 1, maximum: 1000)
        field(:last, :string, max_length: 255)
      end

      output do
        field(:tags, {:array, :string}, required?: true)
        field(:next_last, :string)
      end
    end
  end
end
