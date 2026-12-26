defmodule Jido.Connect.Google.SearchConsole.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.SearchConsole.Client.Response

  for handler <- [
        :handle_site_list_response,
        :handle_site_response,
        :handle_search_analytics_response,
        :handle_sitemap_list_response,
        :handle_url_inspection_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: :malformed}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end

  test "rejects invalid site and sitemap collections" do
    for values <- [42, [nil]] do
      response = {:ok, %{status: 200, body: %{"siteEntry" => values, "sitemap" => values}}}

      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.handle_site_list_response(response)

      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.handle_sitemap_list_response(response)
    end
  end
end
