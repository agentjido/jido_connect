defmodule Jido.Connect.Notion.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Notion.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_search_response,
        :handle_page_response,
        :handle_database_response,
        :handle_query_database_response,
        :handle_block_response,
        :handle_block_children_response,
        :handle_comment_list_response,
        :handle_comment_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: :malformed}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end
end
