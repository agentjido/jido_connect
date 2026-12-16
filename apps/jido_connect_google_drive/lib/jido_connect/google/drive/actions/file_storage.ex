defmodule Jido.Connect.Google.Drive.Actions.FileStorage do
  @moduledoc false

  use Spark.Dsl.Fragment, of: Jido.Connect

  alias Jido.Connect.FileStorage
  alias Jido.Connect.FileStorage.{Item, ListRequest, Page}
  alias Jido.Connect.Google.Drive.Handlers.Actions

  @metadata_scope "https://www.googleapis.com/auth/drive.metadata.readonly"
  @file_scope "https://www.googleapis.com/auth/drive.file"
  @scope_resolver Jido.Connect.Google.Drive.ScopeResolver
  @auth_profiles [:user, :service_account, :domain_delegated_service_account]

  actions do
    action :list_items do
      id("google.drive.storage.items.list")
      resource(:file_storage)
      verb(:list)
      metadata(FileStorage.metadata(:list_items))
      data_classification(:personal_data)
      label("List storage items")
      description("List files and folders by trash status, with optional permissions.")
      handler(Actions.ListItems)
      effect(:read)

      access do
        auth(@auth_profiles, default: :user)
        scopes([@metadata_scope], resolver: @scope_resolver)
      end

      input do
        field(:parent_id, :string, min_length: 1)
        field(:kind, :string, enum: Item.kinds())

        field(:page_size, :integer,
          default: ListRequest.default_page_size(),
          minimum: 1,
          maximum: ListRequest.max_page_size()
        )

        field(:page_token, :string)

        field(:trashed, :boolean,
          default: false,
          description: "List only trashed items when true, or only non-trashed items when false."
        )

        field(:include_shared, :boolean, default: false)
        field(:include_permissions, :boolean, default: false)
      end

      output do
        field(:items, {:schema, Page, :items_schema}, required?: true)
        field(:next_page_token, {:schema, Page, :token_schema}, required?: true)
      end
    end

    action :get_item do
      id("google.drive.storage.item.get")
      resource(:file_storage)
      verb(:get)
      metadata(FileStorage.metadata(:get_item))
      data_classification(:personal_data)
      label("Get storage item")
      description("Get metadata for one file or folder with optional permissions.")
      handler(Actions.GetItem)
      effect(:read)

      access do
        auth(@auth_profiles, default: :user)
        scopes([@metadata_scope], resolver: @scope_resolver)
      end

      input do
        field(:item_id, :string, required?: true, min_length: 1)
        field(:include_permissions, :boolean, default: false)
      end

      output do
        field(:item, {:schema, Item, :object_schema}, required?: true)
      end
    end

    action :move_item do
      id("google.drive.storage.item.move")
      resource(:file_storage)
      verb(:update)
      metadata(FileStorage.metadata(:move_item))
      data_classification(:workspace_metadata)
      label("Move storage item")
      description("Replace an item's parents with one destination folder.")
      handler(Actions.MoveItem)
      effect(:write, confirmation: :required_for_ai)

      access do
        auth(@auth_profiles, default: :user)
        scopes([@file_scope], resolver: @scope_resolver)
      end

      input do
        field(:item_id, :string, required?: true, min_length: 1)
        field(:destination_parent_id, :string, required?: true, min_length: 1)
      end

      output do
        field(:item, {:schema, Item, :object_schema}, required?: true)
      end
    end
  end
end
