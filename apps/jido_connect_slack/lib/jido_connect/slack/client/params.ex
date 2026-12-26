defmodule Jido.Connect.Slack.Client.Params do
  @moduledoc "Slack Web API request parameter and payload helpers."

  alias Jido.Connect.Data

  @doc "Builds Slack request parameters for list channels."
  @spec list_channels_params(map()) :: map()
  def list_channels_params(params) do
    params
    |> Map.take([:types, :exclude_archived, :limit, :cursor, :team_id])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for thread replies."
  @spec thread_replies_params(map()) :: map()
  def thread_replies_params(params) do
    params
    |> Map.take([:channel, :ts, :limit, :cursor, :oldest, :latest, :inclusive])
    |> Data.compact()
  end

  # `conversation_type` selects the scope and the output; Slack never sees it.
  @doc "Builds Slack request parameters for conversation history."
  @spec conversation_history_params(map()) :: map()
  def conversation_history_params(params) do
    params
    |> Map.take([:channel, :cursor, :oldest, :latest, :inclusive, :limit])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for search messages."
  @spec search_messages_params(map()) :: map()
  def search_messages_params(params) do
    search_params(params)
  end

  @doc "Builds Slack request parameters for search."
  @spec search_params(map()) :: map()
  def search_params(params) do
    params
    |> Map.take([:query, :sort, :sort_dir, :count, :page, :cursor, :highlight, :team_id])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for conversation info."
  @spec conversation_info_params(map()) :: map()
  def conversation_info_params(params) do
    params
    |> Map.take([:channel, :include_locale])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for create channel."
  @spec create_channel_params(map()) :: map()
  def create_channel_params(params) do
    params
    |> Map.take([:name, :is_private, :team_id])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for archive conversation."
  @spec archive_conversation_params(map()) :: map()
  def archive_conversation_params(params) do
    params
    |> Map.take([:channel])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for unarchive conversation."
  @spec unarchive_conversation_params(map()) :: map()
  def unarchive_conversation_params(params) do
    params
    |> Map.take([:channel])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for rename conversation."
  @spec rename_conversation_params(map()) :: map()
  def rename_conversation_params(params) do
    params
    |> Map.take([:channel, :name])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for invite conversation."
  @spec invite_conversation_params(map()) :: map()
  def invite_conversation_params(params) do
    params
    |> Map.take([:channel, :users, :force])
    |> maybe_join_users()
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for kick conversation."
  @spec kick_conversation_params(map()) :: map()
  def kick_conversation_params(params) do
    params
    |> Map.take([:channel, :user])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for open conversation."
  @spec open_conversation_params(map()) :: map()
  def open_conversation_params(params) do
    params
    |> Map.take([:users, :channel, :return_im, :prevent_creation])
    |> maybe_join_users()
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for conversation members."
  @spec conversation_members_params(map()) :: map()
  def conversation_members_params(params) do
    params
    |> Map.take([:channel, :limit, :cursor])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for ephemeral message."
  @spec ephemeral_message_params(map()) :: map()
  def ephemeral_message_params(params) do
    params
    |> Map.take([:channel, :user, :text, :thread_ts, :blocks])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for scheduled message."
  @spec scheduled_message_params(map()) :: map()
  def scheduled_message_params(params) do
    params
    |> Map.take([:channel, :text, :post_at, :thread_ts, :reply_broadcast, :blocks])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for delete scheduled message."
  @spec delete_scheduled_message_params(map()) :: map()
  def delete_scheduled_message_params(params) do
    params
    |> Map.take([:channel, :scheduled_message_id])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for list users."
  @spec list_users_params(map()) :: map()
  def list_users_params(params) do
    params
    |> Map.take([:limit, :cursor, :team_id, :include_locale])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for user info."
  @spec user_info_params(map()) :: map()
  def user_info_params(params) do
    params
    |> Map.take([:user, :include_locale])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for lookup user by email."
  @spec lookup_user_by_email_params(map()) :: map()
  def lookup_user_by_email_params(params) do
    params
    |> Map.take([:email])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for team info."
  @spec team_info_params(map()) :: map()
  def team_info_params(params) do
    case Data.get(params, :team_id) do
      nil -> %{}
      team_id -> %{team: team_id}
    end
  end

  @doc "Builds Slack request parameters for reaction."
  @spec reaction_params(map()) :: map()
  def reaction_params(params) do
    params
    |> Map.take([:channel, :timestamp, :name])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for get reactions."
  @spec get_reactions_params(map()) :: map()
  def get_reactions_params(params) do
    params
    |> Map.take([:channel, :timestamp, :file, :file_comment, :full])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for pin list."
  @spec pin_list_params(map()) :: map()
  def pin_list_params(params) do
    params
    |> Map.take([:channel])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for pin."
  @spec pin_params(map()) :: map()
  def pin_params(params) do
    params
    |> Map.take([:channel, :timestamp])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for upload url."
  @spec upload_url_params(map(), binary()) :: map()
  def upload_url_params(params, content) do
    params
    |> Map.take([:filename, :alt_txt, :snippet_type])
    |> Map.put(:length, byte_size(content))
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for complete upload."
  @spec complete_upload_params(map(), map()) :: map()
  def complete_upload_params(params, upload) do
    file =
      %{id: Data.get(upload, :file_id), title: Data.get(params, :title)}
      |> Data.compact()

    params
    |> Map.take([:channel_id, :initial_comment, :thread_ts])
    |> Map.put(:files, [file])
    |> Data.compact()
  end

  @doc "Builds Slack request parameters for share file."
  @spec share_file_params(map()) :: map()
  def share_file_params(params) do
    file =
      %{id: Data.get(params, :file_id), title: Data.get(params, :title)}
      |> Data.compact()

    params
    |> Map.take([:channels, :initial_comment, :thread_ts])
    |> Map.put(:files, [file])
    |> Data.compact()
  end

  @doc "Joins user IDs for Slack methods that accept a comma-separated list."
  @spec maybe_join_users(map()) :: map()
  def maybe_join_users(%{users: users} = params) when is_list(users) do
    Map.put(params, :users, Enum.join(users, ","))
  end

  def maybe_join_users(params), do: params

  @doc "Builds Slack request parameters for delete file."
  @spec delete_file_params(map()) :: map()
  def delete_file_params(params) do
    params
    |> Map.take([:file_id])
    |> Map.new(fn {:file_id, file_id} -> {:file, file_id} end)
    |> Data.compact()
  end
end
