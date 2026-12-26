defmodule Jido.Connect.Notion.Client.Search do
  @moduledoc "Notion search API boundary."

  alias Jido.Connect.Notion.Client.{Response, Transport}

  @doc "Calls the Notion `search` operation for the authenticated workspace."
  @spec search(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def search(params, access_token) when is_map(params) and is_binary(access_token) do
    body = build_search_body(params)

    access_token
    |> Transport.request()
    |> Req.post(url: "/search", json: body)
    |> Response.handle_search_response()
  end

  defp build_search_body(params) do
    params
    |> Map.take([:query, :filter, :sort, :start_cursor, :page_size])
    |> Map.reject(fn {_key, value} -> is_nil(value) end)
    |> Map.new(fn {key, value} -> {Atom.to_string(key), value} end)
  end
end
