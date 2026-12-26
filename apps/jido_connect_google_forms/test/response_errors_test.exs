defmodule Jido.Connect.Google.Forms.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Forms.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_form_response,
        :handle_batch_update_response,
        :handle_watch_response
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
