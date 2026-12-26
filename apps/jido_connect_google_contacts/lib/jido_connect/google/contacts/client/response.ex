defmodule Jido.Connect.Google.Contacts.Client.Response do
  @moduledoc "Google People API response handling for Contacts."

  alias Jido.Connect.Data
  alias Jido.Connect.Google.Contacts.{Client.Transport, Normalizer}

  @doc "Normalizes the person list response and reports Google Contacts API errors."
  @spec handle_person_list_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, people} <-
           normalize_items(
             body,
             "connections",
             &Normalizer.person/1,
             "Google Contacts person list response was invalid"
           ) do
      {:ok,
       %{
         people: people,
         next_page_token: Data.get(body, "nextPageToken"),
         next_sync_token: Data.get(body, "nextSyncToken"),
         total_items: Data.get(body, "totalItems")
       }
       |> Data.compact()}
    end
  end

  def handle_person_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Contacts person list response was invalid", body)
  end

  def handle_person_list_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person response and reports Google Contacts API errors."
  @spec handle_person_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.person/1, "Google Contacts person response was invalid")
  end

  def handle_person_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Contacts person response was invalid", body)
  end

  def handle_person_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person batch get response and reports Google Contacts API errors."
  @spec handle_person_batch_get_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_batch_get_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    handle_person_response_items(
      body,
      "responses",
      "Google Contacts person batch get response was invalid"
    )
  end

  def handle_person_batch_get_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts person batch get response was invalid",
      body
    )
  end

  def handle_person_batch_get_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person search response and reports Google Contacts API errors."
  @spec handle_person_search_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_search_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, people} <-
           normalize_items(
             body,
             "results",
             &normalize_search_result/1,
             "Google Contacts person search response was invalid"
           ) do
      {:ok, %{people: people}}
    end
  end

  def handle_person_search_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Contacts person search response was invalid", body)
  end

  def handle_person_search_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the directory people list response and reports Google Contacts API errors."
  @spec handle_directory_people_list_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_directory_people_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, people} <-
           normalize_items(
             body,
             "people",
             &Normalizer.person/1,
             "Google Contacts directory people response was invalid"
           ) do
      {:ok,
       %{
         people: people,
         next_page_token: Data.get(body, "nextPageToken"),
         next_sync_token: Data.get(body, "nextSyncToken")
       }
       |> Data.compact()}
    end
  end

  def handle_directory_people_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts directory people response was invalid",
      body
    )
  end

  def handle_directory_people_list_response(response),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the directory people search response and reports Google Contacts API errors."
  @spec handle_directory_people_search_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_directory_people_search_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, people} <-
           normalize_items(
             body,
             "people",
             &Normalizer.person/1,
             "Google Contacts directory people search response was invalid"
           ) do
      {:ok,
       %{
         people: people,
         next_page_token: Data.get(body, "nextPageToken"),
         total_size: Data.get(body, "totalSize")
       }
       |> Data.compact()}
    end
  end

  def handle_directory_people_search_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts directory people search response was invalid",
      body
    )
  end

  def handle_directory_people_search_response(response),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the other contacts list response and reports Google Contacts API errors."
  @spec handle_other_contacts_list_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_other_contacts_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, people} <-
           normalize_items(
             body,
             "otherContacts",
             &Normalizer.person/1,
             "Google Contacts other contacts response was invalid"
           ) do
      {:ok,
       %{
         people: people,
         next_page_token: Data.get(body, "nextPageToken"),
         next_sync_token: Data.get(body, "nextSyncToken"),
         total_size: Data.get(body, "totalSize")
       }
       |> Data.compact()}
    end
  end

  def handle_other_contacts_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts other contacts response was invalid",
      body
    )
  end

  def handle_other_contacts_list_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person batch create response and reports Google Contacts API errors."
  @spec handle_person_batch_create_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_batch_create_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    handle_person_response_items(
      body,
      "createdPeople",
      "Google Contacts person batch create response was invalid"
    )
  end

  def handle_person_batch_create_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts person batch create response was invalid",
      body
    )
  end

  def handle_person_batch_create_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person batch update response and reports Google Contacts API errors."
  @spec handle_person_batch_update_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_person_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    case Data.get(body, "updateResult", %{}) do
      update_result when is_map(update_result) ->
        normalize_updates(update_result, body)

      _invalid ->
        invalid_batch_update_response(body)
    end
  end

  def handle_person_batch_update_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    invalid_batch_update_response(body)
  end

  def handle_person_batch_update_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the person batch delete response and reports Google Contacts API errors."
  @spec handle_person_batch_delete_response(term(), map()) :: {:ok, map()} | {:error, term()}
  def handle_person_batch_delete_response({:ok, %{status: status}}, params)
      when status in 200..299 do
    {:ok, %{resource_names: Data.get(params, :resource_names, []), deleted?: true}}
  end

  def handle_person_batch_delete_response(response, _params),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the contact delete response and reports Google Contacts API errors."
  @spec handle_contact_delete_response(term(), map()) :: {:ok, map()} | {:error, term()}
  def handle_contact_delete_response({:ok, %{status: status}}, params) when status in 200..299 do
    {:ok,
     %{
       resource_name: Data.get(params, :resource_name),
       deleted?: true
     }}
  end

  def handle_contact_delete_response(response, _params),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the contact group list response and reports Google Contacts API errors."
  @spec handle_contact_group_list_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_contact_group_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, groups} <-
           normalize_items(
             body,
             "contactGroups",
             &Normalizer.group/1,
             "Google Contacts contact group list response was invalid"
           ) do
      {:ok,
       %{
         groups: groups,
         next_page_token: Data.get(body, "nextPageToken"),
         next_sync_token: Data.get(body, "nextSyncToken")
       }
       |> Data.compact()}
    end
  end

  def handle_contact_group_list_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response(
      "Google Contacts contact group list response was invalid",
      body
    )
  end

  def handle_contact_group_list_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the contact group response and reports Google Contacts API errors."
  @spec handle_contact_group_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_contact_group_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.group/1, "Google Contacts contact group response was invalid")
  end

  def handle_contact_group_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Google Contacts contact group response was invalid", body)
  end

  def handle_contact_group_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the contact group batch get response and reports Google Contacts API errors."
  @spec handle_contact_group_batch_get_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_contact_group_batch_get_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    with {:ok, responses} <- normalize_contact_group_response_items(body) do
      {:ok, %{groups: Enum.map(responses, & &1.group), responses: responses}}
    end
  end

  def handle_contact_group_batch_get_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    invalid_contact_group_batch_get_response(body)
  end

  def handle_contact_group_batch_get_response(response),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the contact group delete response and reports Google Contacts API errors."
  @spec handle_contact_group_delete_response(term(), map()) :: {:ok, map()} | {:error, term()}
  def handle_contact_group_delete_response({:ok, %{status: status}}, params)
      when status in 200..299 do
    {:ok,
     %{
       resource_name: Data.get(params, :resource_name),
       delete_contacts?: Data.get(params, :delete_contacts, false),
       deleted?: true
     }}
  end

  def handle_contact_group_delete_response(response, _params),
    do: Transport.handle_error_response(response)

  @doc "Normalizes the contact group members modify response and reports Google Contacts API errors."
  @spec handle_contact_group_members_modify_response(term(), map()) ::
          {:ok, map()} | {:error, term()}
  def handle_contact_group_members_modify_response({:ok, %{status: status, body: body}}, params)
      when status in 200..299 and is_map(body) do
    {:ok,
     %{
       resource_name: Data.get(params, :resource_name),
       resource_names_to_add: Data.get(params, :resource_names_to_add, []),
       resource_names_to_remove: Data.get(params, :resource_names_to_remove, []),
       not_found_resource_names: Data.get(body, "notFoundResourceNames", []),
       cannot_remove_last_contact_group_resource_names:
         Data.get(body, "canNotRemoveLastContactGroupResourceNames", [])
     }}
  end

  def handle_contact_group_members_modify_response({:ok, %{status: status}}, params)
      when status in 200..299 do
    {:ok,
     %{
       resource_name: Data.get(params, :resource_name),
       resource_names_to_add: Data.get(params, :resource_names_to_add, []),
       resource_names_to_remove: Data.get(params, :resource_names_to_remove, [])
     }}
  end

  def handle_contact_group_members_modify_response(response, _params),
    do: Transport.handle_error_response(response)

  defp normalize_one(body, normalizer, message) do
    case normalizer.(body) do
      {:ok, item} -> {:ok, item}
      {:error, _error} -> Transport.invalid_success_response(message, body)
    end
  end

  defp handle_person_response_items(body, key, message) do
    with {:ok, responses} <- normalize_person_response_items(body, key, message) do
      {:ok, %{people: Enum.map(responses, & &1.person), responses: responses}}
    end
  end

  defp normalize_person_response_items(body, key, message) do
    case Data.get(body, key, []) do
      items when is_list(items) ->
        normalize_people(items, message, body)

      _invalid ->
        Transport.invalid_success_response(message, body)
    end
  end

  defp normalize_person_response(payload) when is_map(payload) do
    with person when is_map(person) <- Data.get(payload, "person"),
         {:ok, normalized} <- Normalizer.person(person) do
      {:ok, %{person: normalized, status: Data.get(payload, "status")}}
    else
      _invalid -> {:error, :invalid_person_response}
    end
  end

  defp normalize_person_response(_payload), do: {:error, :invalid_person_response}

  defp invalid_batch_update_response(body) do
    Transport.invalid_success_response(
      "Google Contacts person batch update response was invalid",
      body
    )
  end

  defp normalize_contact_group_response_items(body) do
    case Data.get(body, "responses", []) do
      items when is_list(items) ->
        normalize_groups(items, body)

      _invalid ->
        invalid_contact_group_batch_get_response(body)
    end
  end

  defp normalize_contact_group_response(payload) when is_map(payload) do
    with group when is_map(group) <- Data.get(payload, "contactGroup"),
         {:ok, normalized} <- Normalizer.group(group) do
      {:ok,
       %{
         requested_resource_name: Data.get(payload, "requestedResourceName"),
         group: normalized,
         status: Data.get(payload, "status")
       }}
    else
      _invalid -> {:error, :invalid_contact_group_response}
    end
  end

  defp normalize_contact_group_response(_payload), do: {:error, :invalid_contact_group_response}

  defp invalid_contact_group_batch_get_response(body) do
    Transport.invalid_success_response(
      "Google Contacts contact group batch get response was invalid",
      body
    )
  end

  defp normalize_items(body, key, normalizer, message) do
    case Data.get(body, key, []) do
      items when is_list(items) ->
        normalize_list_items(items, normalizer, message, body)

      _invalid ->
        Transport.invalid_success_response(message, body)
    end
  end

  defp normalize_search_result(result) do
    case Data.get(result, "person") do
      person when is_map(person) -> Normalizer.person(person)
      _missing -> {:error, :missing_person}
    end
  end

  defp normalize_list_items(items, normalizer, message, body) do
    items
    |> Enum.reduce_while({:ok, []}, fn payload, {:ok, acc} ->
      case normalizer.(payload) do
        {:ok, item} -> {:cont, {:ok, [item | acc]}}
        {:error, _error} -> {:halt, Transport.invalid_success_response(message, body)}
      end
    end)
    |> case do
      {:ok, items} -> {:ok, Enum.reverse(items)}
      {:error, error} -> {:error, error}
    end
  end

  defp normalize_updates(update_result, body) do
    update_result
    |> Enum.reduce_while({:ok, %{}}, fn {resource_name, payload}, {:ok, acc} ->
      case normalize_person_response(payload) do
        {:ok, response} -> {:cont, {:ok, Map.put(acc, resource_name, response)}}
        {:error, _error} -> {:halt, invalid_batch_update_response(body)}
      end
    end)
    |> case do
      {:ok, responses} ->
        people = Enum.map(responses, fn {_key, response} -> response.person end)
        {:ok, %{people: people, responses: responses}}

      {:error, error} ->
        {:error, error}
    end
  end

  defp normalize_people(items, message, body) do
    items
    |> Enum.reduce_while({:ok, []}, fn payload, {:ok, acc} ->
      case normalize_person_response(payload) do
        {:ok, response} -> {:cont, {:ok, [response | acc]}}
        {:error, _error} -> {:halt, Transport.invalid_success_response(message, body)}
      end
    end)
    |> case do
      {:ok, responses} -> {:ok, Enum.reverse(responses)}
      {:error, error} -> {:error, error}
    end
  end

  defp normalize_groups(items, body) do
    items
    |> Enum.reduce_while({:ok, []}, fn payload, {:ok, acc} ->
      case normalize_contact_group_response(payload) do
        {:ok, response} -> {:cont, {:ok, [response | acc]}}
        {:error, _error} -> {:halt, invalid_contact_group_batch_get_response(body)}
      end
    end)
    |> case do
      {:ok, responses} -> {:ok, Enum.reverse(responses)}
      {:error, error} -> {:error, error}
    end
  end
end
