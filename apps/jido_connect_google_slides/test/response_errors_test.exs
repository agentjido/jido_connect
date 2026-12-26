defmodule Jido.Connect.Google.Slides.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Slides.Client.Response
  alias Jido.Connect.Error.ProviderError

  for handler <- [
        :handle_presentation_response,
        :handle_batch_update_response,
        :handle_thumbnail_response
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
