defmodule Jido.Connect.Google.Analytics.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.Analytics.Client.Response

  for handler <- [
        :handle_metadata_response,
        :handle_report_response,
        :handle_batch_report_response,
        :handle_realtime_report_response,
        :handle_property_summaries_response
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
