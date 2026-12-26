defmodule Jido.Connect.Runtime.Options do
  @moduledoc false

  alias Jido.Connect.Context

  @spec resolve(:credential_resolver | :policy, term(), Context.t() | nil) :: term()
  def resolve(key, nil, %Context{} = context), do: Map.fetch!(context, key)
  def resolve(:credential_resolver, false, _context), do: nil
  def resolve(_key, value, _context), do: value
end
