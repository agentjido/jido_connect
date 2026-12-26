defmodule Jido.Connect.Jira.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Jira.Client.Response

  for handler <- [
        :handle_issue_create_response,
        :handle_project_list_response,
        :handle_project_response,
        :handle_field_schema_list_response,
        :handle_comment_response,
        :handle_map_response
      ] do
    test "#{handler} rejects malformed success bodies" do
      body =
        if unquote(handler) in [:handle_comment_response, :handle_field_schema_list_response],
          do: %{},
          else: :malformed

      assert {:error, %ProviderError{reason: :invalid_response}} =
               Response.unquote(handler)({:ok, %{status: 200, body: body}})
    end

    test "#{handler} normalizes transport failures" do
      assert {:error, %ProviderError{}} = Response.unquote(handler)({:error, :timeout})
    end
  end
end
