defmodule Jido.Connect.Zot.Client.Repositories do
  @moduledoc false
  alias Jido.Connect.Zot.Client.{Paths, Transport}

  def list(runtime, input) do
    page(runtime, "/v2/_catalog", "repositories", :repositories, input)
  end

  def tags(runtime, input) do
    with :ok <- Paths.repository(input[:repository]) do
      page(runtime, "/v2/#{input.repository}/tags/list", "tags", :tags, input)
    end
  end

  defp page(runtime, path, key, output, input) do
    limit = Map.get(input, :limit, 100)
    last = Map.get(input, :last)

    with true <- is_integer(limit) and limit in 1..1000,
         true <- is_nil(last) or (is_binary(last) and byte_size(last) <= 255),
         {:ok, response} <-
           Transport.request(runtime, :get, path,
             params: Enum.reject([n: limit, last: last], fn {_, v} -> is_nil(v) end)
           )
           |> Transport.expect([200], :get),
         {:ok, body} <- Transport.json(response),
         {:ok, values} <- values(body, key) do
      {:ok,
       %{
         output => values,
         next_last: if(length(values) >= limit, do: List.last(values), else: nil)
       }}
    else
      false -> Paths.invalid(:pagination)
      {:error, _} = error -> error
    end
  end

  defp values(body, key) do
    case Map.fetch(body, key) do
      {:ok, nil} ->
        {:ok, []}

      {:ok, values} when is_list(values) ->
        if Enum.all?(values, &is_binary/1), do: {:ok, values}, else: Transport.invalid_response()

      _ ->
        Transport.invalid_response()
    end
  end
end
