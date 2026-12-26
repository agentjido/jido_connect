defmodule Jido.Connect.Asana.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Asana.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_workspace_list_response,
        :handle_project_list_response,
        :handle_task_list_response,
        :handle_task_response,
        :handle_story_list_response,
        :handle_story_response,
        :handle_user_response,
        :handle_user_list_response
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
