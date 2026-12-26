defmodule Jido.Connect.Google.Contacts.ValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Contacts.Client.Response
  alias Jido.Connect.Google.Contacts.Handlers.Actions.Helpers

  test "rejects malformed lists and entries in batch and list responses" do
    for values <- [42, [nil]] do
      response =
        {:ok,
         %{
           status: 200,
           body: %{
             "responses" => values,
             "connections" => values,
             "results" => values,
             "contactGroups" => values
           }
         }}

      assert {:error, _} = Response.handle_person_batch_get_response(response)
      assert {:error, _} = Response.handle_person_list_response(response)
      assert {:error, _} = Response.handle_contact_group_list_response(response)
      assert {:error, _} = Response.handle_contact_group_batch_get_response(response)
      assert {:error, _} = Response.handle_person_search_response(response)
    end

    for updates <- [[], %{"people/1" => %{}}] do
      assert {:error, _} =
               Response.handle_person_batch_update_response(
                 {:ok, %{status: 200, body: %{"updateResult" => updates}}}
               )
    end
  end

  test "checks each requested contact field and resource name" do
    for values <- [[], [""], nil, "bad"] do
      assert {:error, _} =
               Helpers.validate_any_resource_names(%{add: values}, [:add, :remove], :invalid)

      assert {:error, _} = Helpers.validate_resource_names(%{resource_names: values}, :invalid)
    end

    for contacts <- [[], nil, [%{}], [%{resource_name: "people/1", etag: " "}]] do
      assert {:error, _} =
               Helpers.validate_contacts(%{contacts: contacts}, :invalid,
                 resource_name?: true,
                 etag?: true
               )
    end
  end
end
