defmodule Jido.Connect.Google.Docs.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.Docs.Client.Response

  for handler <- [
        :handle_document_response,
        :handle_batch_update_response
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
