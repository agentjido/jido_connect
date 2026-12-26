defmodule Jido.Connect.Google.Contacts.Client.OtherContacts do
  @moduledoc "Google People API boundary for otherContacts resources."

  alias Jido.Connect.Google.Contacts.Client.{Params, Response, Transport}
  alias Jido.Connect.Http

  @doc "Calls the Google Contacts `list_other_contacts` operation using the supplied request parameters."
  @spec list_other_contacts(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_other_contacts(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/v1/otherContacts", Params.list_other_contacts_params(params))
    )
    |> Response.handle_other_contacts_list_response()
  end

  @doc "Calls the Google Contacts `search_other_contacts` operation with `query`."
  @spec search_other_contacts(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def search_other_contacts(%{query: query} = params, access_token)
      when is_binary(query) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/v1/otherContacts:search",
          Params.search_other_contacts_params(params)
        )
    )
    |> Response.handle_person_search_response()
  end

  @doc "Calls the Google Contacts `copy_other_contact` operation with `resource_name`."
  @spec copy_other_contact(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def copy_other_contact(%{resource_name: resource_name} = params, access_token)
      when is_binary(resource_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v1/#{resource_path(resource_name)}:copyOtherContactToMyContactsGroup",
      json: Params.copy_other_contact_body(params)
    )
    |> Response.handle_person_response()
  end

  defp resource_path(resource_name) do
    resource_name
    |> String.split("/")
    |> Enum.map_join("/", fn segment -> URI.encode(segment, &URI.char_unreserved?/1) end)
  end
end
