defmodule Jido.Connect.Slack.Client.Messages do
  @moduledoc "Slack message and message-search API boundary."

  alias Jido.Connect.Data
  alias Jido.Connect.Slack.Client.{Params, Response, Transport}

  @doc "Calls Slack’s `chat.postMessage` method."
  @spec post_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def post_message(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/chat.postMessage", json: Data.compact(attrs))
    |> Response.handle_message_response()
  end

  @doc "Runs the Slack `post_ephemeral` operation with the supplied token."
  @spec post_ephemeral(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def post_ephemeral(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/chat.postEphemeral", json: Params.ephemeral_message_params(attrs))
    |> Response.handle_ephemeral_message_response(attrs)
  end

  @doc "Calls Slack’s `chat.scheduleMessage` method."
  @spec schedule_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def schedule_message(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/chat.scheduleMessage", json: Params.scheduled_message_params(attrs))
    |> Response.handle_scheduled_message_response()
  end

  @doc "Runs the Slack `delete_scheduled_message` operation with the supplied token."
  @spec delete_scheduled_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_scheduled_message(attrs, access_token)
      when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(
      url: "/chat.deleteScheduledMessage",
      json: Params.delete_scheduled_message_params(attrs)
    )
    |> Response.handle_delete_scheduled_message_response(attrs)
  end

  @doc "Calls Slack’s `chat.update` method."
  @spec update_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def update_message(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/chat.update", json: Data.compact(attrs))
    |> Response.handle_message_response()
  end

  @doc "Runs the Slack `delete_message` operation with the supplied token."
  @spec delete_message(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_message(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/chat.delete", json: Data.compact(attrs))
    |> Response.handle_delete_message_response()
  end

  @doc "Calls Slack’s `conversations.replies` method."
  @spec get_thread_replies(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_thread_replies(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/conversations.replies", params: Params.thread_replies_params(params))
    |> Response.handle_thread_replies_response(params)
  end

  @doc "Runs the Slack `search_messages` operation with the supplied token."
  @spec search_messages(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def search_messages(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/search.messages", params: Params.search_messages_params(params))
    |> Response.handle_search_messages_response()
  end
end
