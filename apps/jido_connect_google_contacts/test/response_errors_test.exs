defmodule Jido.Connect.Google.Contacts.Client.ResponseErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.Google.Contacts.Client.Response

  for handler <- [
        :handle_person_list_response,
        :handle_person_response,
        :handle_person_batch_get_response,
        :handle_person_search_response,
        :handle_directory_people_list_response,
        :handle_directory_people_search_response,
        :handle_other_contacts_list_response,
        :handle_person_batch_create_response,
        :handle_contact_group_list_response,
        :handle_contact_group_response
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
