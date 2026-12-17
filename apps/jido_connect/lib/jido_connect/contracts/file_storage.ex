defmodule Jido.Connect.FileStorage do
  @moduledoc """
  Provider-neutral metadata operations for file storage.

  Providers opt in per action by setting `resource: :file_storage` and the
  action metadata returned by `metadata/1`. Hosts can filter the existing
  catalog by resource and match the contract and operation in each tool
  descriptor. IDs and page tokens are opaque and scoped to the connection.
  """

  @type operation :: :list_items | :get_item | :move_item

  @doc "Returns the ActionSpec metadata for an opt-in file storage v1 operation."
  @spec metadata(operation()) :: %{contract: String.t(), operation: String.t()}
  def metadata(operation) when operation in [:list_items, :get_item, :move_item] do
    %{contract: "file_storage.v1", operation: Atom.to_string(operation)}
  end
end
