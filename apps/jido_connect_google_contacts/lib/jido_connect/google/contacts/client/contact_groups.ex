defmodule Jido.Connect.Google.Contacts.Client.ContactGroups do
  @moduledoc "Google People API boundary for contact group reads and mutations."

  alias Jido.Connect.Google.Contacts.Client.{Params, Response, Transport}
  alias Jido.Connect.Http

  @doc "Calls the Google Contacts `list_contact_groups` operation using the supplied request parameters."
  @spec list_contact_groups(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_contact_groups(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/v1/contactGroups", Params.list_contact_groups_params(params))
    )
    |> Response.handle_contact_group_list_response()
  end

  @doc "Calls the Google Contacts `get_contact_group` operation with `resource_name`."
  @spec get_contact_group(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_contact_group(%{resource_name: resource_name} = params, access_token)
      when is_binary(resource_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/v1/#{resource_path(resource_name)}",
          Params.get_contact_group_params(params)
        )
    )
    |> Response.handle_contact_group_response()
  end

  @doc "Calls the Google Contacts `batch_get_contact_groups` operation with `resource_names`."
  @spec batch_get_contact_groups(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def batch_get_contact_groups(%{resource_names: resource_names} = params, access_token)
      when is_list(resource_names) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/v1/contactGroups:batchGet",
          Params.batch_get_contact_groups_params(params)
        )
    )
    |> Response.handle_contact_group_batch_get_response()
  end

  @doc "Calls the Google Contacts `create_contact_group` operation using the supplied request parameters."
  @spec create_contact_group(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_contact_group(params, access_token)
      when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v1/contactGroups",
      params: Params.create_contact_group_params(params),
      json: Params.contact_group_body(params)
    )
    |> Response.handle_contact_group_response()
  end

  @doc "Calls the Google Contacts `update_contact_group` operation with `resource_name`."
  @spec update_contact_group(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_contact_group(%{resource_name: resource_name} = params, access_token)
      when is_binary(resource_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.put(
      url: "/v1/#{resource_path(resource_name)}",
      params: Params.update_contact_group_params(params),
      json: Params.contact_group_body(params)
    )
    |> Response.handle_contact_group_response()
  end

  @doc "Calls the Google Contacts `delete_contact_group` operation with `resource_name`."
  @spec delete_contact_group(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_contact_group(%{resource_name: resource_name} = params, access_token)
      when is_binary(resource_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(
      url: "/v1/#{resource_path(resource_name)}",
      params: Params.delete_contact_group_params(params)
    )
    |> Response.handle_contact_group_delete_response(params)
  end

  @doc "Calls the Google Contacts `modify_contact_group_members` operation with `resource_name`."
  @spec modify_contact_group_members(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def modify_contact_group_members(%{resource_name: resource_name} = params, access_token)
      when is_binary(resource_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/v1/#{resource_path(resource_name)}/members:modify",
      json: Params.modify_contact_group_members_body(params)
    )
    |> Response.handle_contact_group_members_modify_response(params)
  end

  defp resource_path(resource_name) do
    resource_name
    |> String.split("/")
    |> Enum.map_join("/", fn segment -> URI.encode(segment, &URI.char_unreserved?/1) end)
  end
end
