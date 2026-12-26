defmodule Jido.Connect.Jira.Previews.Support do
  @moduledoc false

  @spec byte_count(term()) :: non_neg_integer()
  def byte_count(value) when is_binary(value), do: byte_size(value)
  def byte_count(_value), do: 0

  @spec item_count(term()) :: non_neg_integer()
  def item_count(value) when is_list(value), do: length(value)
  def item_count(_value), do: 0

  @spec changed_fields(map(), list()) :: list()
  def changed_fields(input, excluded \\ []) do
    input
    |> Enum.reject(fn {key, value} -> key in excluded or is_nil(value) end)
    |> Enum.map(fn {key, _value} -> Atom.to_string(key) end)
    |> Enum.sort()
  end
end
