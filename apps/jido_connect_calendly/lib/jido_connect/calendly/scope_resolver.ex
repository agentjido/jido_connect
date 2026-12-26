defmodule Jido.Connect.Calendly.ScopeResolver do
  @moduledoc """
  Resolves Calendly OAuth scopes.

  Calendly uses a small set of scopes (`view`, `edit`, `webhook`). The scaffold
  keeps scope behavior package-local so later action families can choose
  provider-specific least-privilege scopes.
  """

  @doc "Returns the scopes required to run the requested operation."
  @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  def required_scopes(_operation, _input, _connection), do: []
end
