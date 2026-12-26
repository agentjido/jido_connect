defmodule Jido.Connect.Jira.Client.Normalizer.Collection do
  @moduledoc false

  @spec normalize_all(list(), (term() -> {:ok, term()} | :error)) :: {:ok, list()} | :error
  def normalize_all(values, fun) do
    Enum.reduce_while(values, {:ok, []}, fn value, {:ok, acc} ->
      case fun.(value) do
        {:ok, normalized} -> {:cont, {:ok, [normalized | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, normalized} -> {:ok, Enum.reverse(normalized)}
      :error -> :error
    end
  end
end
