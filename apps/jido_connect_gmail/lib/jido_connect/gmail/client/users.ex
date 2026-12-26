defmodule Jido.Connect.Gmail.Client.Users do
  @moduledoc "Gmail users API boundary."

  alias Jido.Connect.Gmail.Client.{Params, Response, Transport}
  alias Jido.Connect.Http

  # Trash and untrash take no request body. Mint sends Content-Length only
  # with a body, and Google rejects a POST without one with 411.
  @empty_body ""

  @doc "Calls the Gmail `get_profile` operation for the authenticated account."
  @spec get_profile(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_profile(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/gmail/v1/users/me/profile")
    |> Response.handle_profile_response()
  end

  @doc "Calls the Gmail `list_labels` operation for the authenticated account."
  @spec list_labels(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_labels(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/gmail/v1/users/me/labels")
    |> Response.handle_label_list_response()
  end

  @doc "Calls the Gmail `get_label` operation for the authenticated account."
  @spec get_label(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_label(%{label_id: label_id}, access_token)
      when is_binary(label_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/gmail/v1/users/me/labels/#{encode_path_segment(label_id)}")
    |> Response.handle_label_response()
  end

  @doc "Calls the Gmail `list_messages` operation for the authenticated account."
  @spec list_messages(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_messages(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/gmail/v1/users/me/messages", Params.message_list_params(params))
    )
    |> Response.handle_message_list_response()
  end

  @doc "Calls the Gmail `get_message` operation for the authenticated account."
  @spec get_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_message(%{message_id: message_id} = params, access_token)
      when is_binary(message_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}",
          Params.metadata_get_params(params)
        )
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `list_threads` operation for the authenticated account."
  @spec list_threads(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_threads(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/gmail/v1/users/me/threads", Params.thread_list_params(params))
    )
    |> Response.handle_thread_list_response()
  end

  @doc "Calls the Gmail `get_thread` operation for the authenticated account."
  @spec get_thread(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_thread(%{thread_id: thread_id} = params, access_token)
      when is_binary(thread_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/gmail/v1/users/me/threads/#{encode_path_segment(thread_id)}",
          Params.metadata_get_params(params)
        )
    )
    |> Response.handle_thread_response()
  end

  @doc "Calls the Gmail `list_drafts` operation for the authenticated account."
  @spec list_drafts(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_drafts(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/gmail/v1/users/me/drafts", Params.draft_list_params(params))
    )
    |> Response.handle_draft_list_response()
  end

  @doc "Calls the Gmail `get_draft` operation for the authenticated account."
  @spec get_draft(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_draft(%{draft_id: draft_id} = params, access_token)
      when is_binary(draft_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        Http.url_with_query(
          "/gmail/v1/users/me/drafts/#{encode_path_segment(draft_id)}",
          Params.metadata_get_params(params)
        )
    )
    |> Response.handle_draft_response()
  end

  @doc "Calls the Gmail `list_history` operation for the authenticated account."
  @spec list_history(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_history(%{start_history_id: start_history_id} = params, access_token)
      when is_binary(start_history_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: Http.url_with_query("/gmail/v1/users/me/history", Params.history_list_params(params))
    )
    |> Response.handle_history_list_response()
  end

  @doc "Calls the Gmail `get_attachment` operation for the authenticated account."
  @spec get_attachment(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_attachment(%{message_id: message_id, attachment_id: attachment_id}, access_token)
      when is_binary(message_id) and is_binary(attachment_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url:
        "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}/attachments/#{encode_path_segment(attachment_id)}"
    )
    |> Response.handle_attachment_response()
  end

  @doc "Calls the Gmail `start_watch` operation for the authenticated account."
  @spec start_watch(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def start_watch(%{topic_name: topic_name} = params, access_token)
      when is_binary(topic_name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/gmail/v1/users/me/watch", json: Params.watch_body(params))
    |> Response.handle_watch_response()
  end

  @doc "Calls the Gmail `stop_watch` operation for the authenticated account."
  @spec stop_watch(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def stop_watch(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/gmail/v1/users/me/stop", json: %{})
    |> Response.handle_stop_watch_response()
  end

  @doc "Calls the Gmail `send_message` operation for the authenticated account."
  @spec send_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def send_message(%{raw: raw} = params, access_token)
      when is_binary(raw) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/send",
      json: Params.send_message_body(params)
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `create_draft` operation for the authenticated account."
  @spec create_draft(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_draft(%{raw: raw} = params, access_token)
      when is_binary(raw) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/drafts",
      json: Params.create_draft_body(params)
    )
    |> Response.handle_draft_response()
  end

  @doc "Calls the Gmail `update_draft` operation for the authenticated account."
  @spec update_draft(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_draft(%{draft_id: draft_id, raw: raw} = params, access_token)
      when is_binary(draft_id) and is_binary(raw) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.put(
      url: "/gmail/v1/users/me/drafts/#{encode_path_segment(draft_id)}",
      json: Params.update_draft_body(params)
    )
    |> Response.handle_draft_response()
  end

  @doc "Calls the Gmail `send_draft` operation for the authenticated account."
  @spec send_draft(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def send_draft(%{draft_id: draft_id} = params, access_token)
      when is_binary(draft_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/drafts/send",
      json: Params.send_draft_body(params)
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `delete_draft` operation for the authenticated account."
  @spec delete_draft(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_draft(%{draft_id: draft_id}, access_token)
      when is_binary(draft_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/gmail/v1/users/me/drafts/#{encode_path_segment(draft_id)}")
    |> Response.handle_empty_response(%{deleted?: true, draft_id: draft_id})
  end

  @doc "Calls the Gmail `create_label` operation for the authenticated account."
  @spec create_label(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_label(%{name: name} = params, access_token)
      when is_binary(name) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/labels",
      json: Params.label_body(params)
    )
    |> Response.handle_label_response()
  end

  @doc "Calls the Gmail `update_label` operation for the authenticated account."
  @spec update_label(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_label(%{label_id: label_id} = params, access_token)
      when is_binary(label_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.put(
      url: "/gmail/v1/users/me/labels/#{encode_path_segment(label_id)}",
      json: Params.label_body(params)
    )
    |> Response.handle_label_response()
  end

  @doc "Calls the Gmail `delete_label` operation for the authenticated account."
  @spec delete_label(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_label(%{label_id: label_id}, access_token)
      when is_binary(label_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/gmail/v1/users/me/labels/#{encode_path_segment(label_id)}")
    |> Response.handle_empty_response(%{deleted?: true, label_id: label_id})
  end

  @doc "Calls the Gmail `apply_message_labels` operation for the authenticated account."
  @spec apply_message_labels(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def apply_message_labels(%{message_id: message_id} = params, access_token)
      when is_binary(message_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}/modify",
      json: Params.modify_labels_body(params)
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `batch_modify_messages` operation for the authenticated account."
  @spec batch_modify_messages(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def batch_modify_messages(%{message_ids: message_ids} = params, access_token)
      when is_list(message_ids) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/batchModify",
      json: Params.batch_modify_messages_body(params)
    )
    |> Response.handle_empty_response(%{
      modified?: true,
      message_ids: message_ids,
      add_label_ids: Map.get(params, :add_label_ids, []),
      remove_label_ids: Map.get(params, :remove_label_ids, [])
    })
  end

  @doc "Calls the Gmail `trash_message` operation for the authenticated account."
  @spec trash_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def trash_message(%{message_id: message_id}, access_token)
      when is_binary(message_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}/trash",
      body: @empty_body
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `untrash_message` operation for the authenticated account."
  @spec untrash_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def untrash_message(%{message_id: message_id}, access_token)
      when is_binary(message_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}/untrash",
      body: @empty_body
    )
    |> Response.handle_message_response()
  end

  @doc "Calls the Gmail `delete_message` operation for the authenticated account."
  @spec delete_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_message(%{message_id: message_id}, access_token)
      when is_binary(message_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/gmail/v1/users/me/messages/#{encode_path_segment(message_id)}")
    |> Response.handle_empty_response(%{deleted?: true, message_id: message_id})
  end

  @doc "Calls the Gmail `batch_delete_messages` operation for the authenticated account."
  @spec batch_delete_messages(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def batch_delete_messages(%{message_ids: message_ids} = params, access_token)
      when is_list(message_ids) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/messages/batchDelete",
      json: Params.batch_delete_messages_body(params)
    )
    |> Response.handle_empty_response(%{deleted?: true, message_ids: message_ids})
  end

  @doc "Calls the Gmail `modify_thread` operation for the authenticated account."
  @spec modify_thread(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def modify_thread(%{thread_id: thread_id} = params, access_token)
      when is_binary(thread_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/threads/#{encode_path_segment(thread_id)}/modify",
      json: Params.modify_labels_body(params)
    )
    |> Response.handle_thread_response()
  end

  @doc "Calls the Gmail `trash_thread` operation for the authenticated account."
  @spec trash_thread(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def trash_thread(%{thread_id: thread_id}, access_token)
      when is_binary(thread_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/threads/#{encode_path_segment(thread_id)}/trash",
      body: @empty_body
    )
    |> Response.handle_thread_response()
  end

  @doc "Calls the Gmail `untrash_thread` operation for the authenticated account."
  @spec untrash_thread(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def untrash_thread(%{thread_id: thread_id}, access_token)
      when is_binary(thread_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/gmail/v1/users/me/threads/#{encode_path_segment(thread_id)}/untrash",
      body: @empty_body
    )
    |> Response.handle_thread_response()
  end

  @doc "Calls the Gmail `delete_thread` operation for the authenticated account."
  @spec delete_thread(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_thread(%{thread_id: thread_id}, access_token)
      when is_binary(thread_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.delete(url: "/gmail/v1/users/me/threads/#{encode_path_segment(thread_id)}")
    |> Response.handle_empty_response(%{deleted?: true, thread_id: thread_id})
  end

  defp encode_path_segment(value), do: URI.encode(value, &URI.char_unreserved?/1)
end
