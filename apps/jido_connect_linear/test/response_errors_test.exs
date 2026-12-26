defmodule Jido.Connect.Linear.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Linear.Client.Response

  for handler <- [
        :handle_graphql_response,
        :handle_issue_response,
        :handle_issue_search_response,
        :handle_issue_create_response,
        :handle_issue_update_response,
        :handle_team_list_response,
        :handle_comment_response,
        :handle_comments_list_response,
        :handle_team_get_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: %{}}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end
end
