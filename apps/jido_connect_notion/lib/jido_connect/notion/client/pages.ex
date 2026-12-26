defmodule Jido.Connect.Notion.Client.Pages do
  @moduledoc "Notion page read and write API boundary."

  alias Jido.Connect.Notion.Client.{Response, Transport}

  @doc "Calls the Notion `get_page` operation for the authenticated workspace."
  @spec get_page(String.t(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_page(page_id, access_token)
      when is_binary(page_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/pages/#{URI.encode(page_id, &URI.char_unreserved?/1)}")
    |> Response.handle_page_response()
  end

  @doc "Calls the Notion `create_page` operation for the authenticated workspace."
  @spec create_page(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_page(params, access_token) when is_map(params) and is_binary(access_token) do
    body = build_page_body(params)

    access_token
    |> Transport.request()
    |> Req.post(url: "/pages", json: body)
    |> Response.handle_page_response()
  end

  @doc "Calls the Notion `update_page` operation for the authenticated workspace."
  @spec update_page(String.t(), map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_page(page_id, params, access_token)
      when is_binary(page_id) and is_map(params) and is_binary(access_token) do
    body = build_page_body(params)

    access_token
    |> Transport.request()
    |> Req.patch(
      url: "/pages/#{URI.encode(page_id, &URI.char_unreserved?/1)}",
      json: body
    )
    |> Response.handle_page_response()
  end

  defp build_page_body(params) do
    params
    |> Map.take([:parent, :properties, :children, :archived, :cover, :icon])
    |> Map.reject(fn {_key, value} -> is_nil(value) end)
    |> Map.new(fn {key, value} -> {Atom.to_string(key), value} end)
  end
end
