defmodule Jido.Connect.Zot do
  @moduledoc "Zot registry actions and native webhook triggers with host-owned credentials."
  use Jido.Connect,
    fragments: [
      Jido.Connect.Zot.Actions.Registry,
      Jido.Connect.Zot.Actions.Repositories,
      Jido.Connect.Zot.Actions.Images,
      Jido.Connect.Zot.Triggers.Repositories,
      Jido.Connect.Zot.Triggers.Images,
      Jido.Connect.Zot.Triggers.Scans
    ]

  integration do
    id(:zot)
    name("Zot")
    description("Browse and upload OCI images and receive native Zot registry events.")
    category(:developer_tools)
    docs(["https://zotregistry.dev/v2.1.22/developer-guide/api-user-guide/"])
  end

  catalog do
    package(:jido_connect_zot)
    status(:experimental)
    tags([:zot, :oci, :registry, :containers])
  end

  auth do
    api_key :api_key do
      default?(true)
      owner(:system)
      subject(:registry_user)
      label("Zot API key")
      setup(:zot_api_key)
      credential_fields([:base_url, :username, :api_key])
      lease_fields([:base_url, :username, :api_key])
    end
  end

  policies do
    policy :registry_access do
      label("Registry and repository access")
      description("Host authorizes the actor, registry, repository, and upload source reference.")
      subject({:credential, :base_url})
      owner({:connection, :owner})
      decision(:allow_operation)
    end
  end

  defdelegate catalog_packs(), to: Jido.Connect.Zot.CatalogPacks, as: :all
end
