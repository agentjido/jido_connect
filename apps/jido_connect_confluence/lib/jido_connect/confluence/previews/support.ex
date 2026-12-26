defmodule Jido.Connect.Confluence.Previews.Support do
  @moduledoc false

  @spec character_count(term()) :: non_neg_integer()
  def character_count(value) when is_binary(value), do: String.length(value)
  def character_count(_value), do: 0
end
