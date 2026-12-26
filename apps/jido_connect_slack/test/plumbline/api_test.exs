defmodule JidoConnectSlack.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Slack.AppManifest do
    @function build: 1
    @spec build(String.t(), [option()]) :: map()
    @spec creation_url(map()) :: String.t()
    @type option() ::
            {:bot_display_name, String.t()}
            | {:description, String.t()}
            | {:include_events?, boolean()}
            | {:include_interactivity?, boolean()}
            | {:name, String.t()}
            | {:scopes, [String.t()]}
            | {:user_events, [String.t()]}
            | {:user_scopes, [String.t()]}
  end

  public_api Jido.Connect.Slack.BlockAction do
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct action_id: :required,
            action_ts: :required,
            api_app_id: :required,
            block_id: :required,
            channel_id: :required,
            enterprise_id: :optional,
            message_ts: :required,
            team_id: :required,
            thread_ts: :optional,
            user_id: :required,
            user_team_id: :optional,
            value: :required
    @type t() :: %Jido.Connect.Slack.BlockAction{
            action_id: binary(),
            action_ts: binary(),
            api_app_id: binary(),
            block_id: binary(),
            channel_id: binary(),
            enterprise_id: binary() | nil | nil,
            message_ts: binary(),
            team_id: binary(),
            thread_ts: binary() | nil | nil,
            user_id: binary(),
            user_team_id: binary() | nil | nil,
            value: binary()
          }
  end

  public_api Jido.Connect.Slack.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Slack.Client.Conversations do
    @spec archive_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_channel(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_conversation_history(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_conversation_info(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec invite_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec kick_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_channels(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_conversation_members(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec open_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec rename_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec unarchive_conversation(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Files do
    @spec delete_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_files(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec share_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec upload_file(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Identity do
    @spec auth_test(String.t()) :: {:error, term()} | {:ok, map()}
    @spec team_info(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Messages do
    @spec delete_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_scheduled_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_thread_replies(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec post_ephemeral(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec post_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec schedule_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_messages(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Normalizer do
    @spec normalize_channel(map()) :: map()
    @spec normalize_conversation(map()) :: map()
    @spec normalize_history_message(map(), map()) :: {:error, term()} | {:ok, map()}
    @spec normalize_profile(map()) :: map() | nil
    @spec normalize_user(map()) :: map()
    @spec normalize_user_info(map()) :: map()
  end

  public_api Jido.Connect.Slack.Client.Params do
    @spec archive_conversation_params(map()) :: map()
    @spec complete_upload_params(map(), map()) :: map()
    @spec conversation_history_params(map()) :: map()
    @spec conversation_info_params(map()) :: map()
    @spec conversation_members_params(map()) :: map()
    @spec create_channel_params(map()) :: map()
    @spec delete_file_params(map()) :: map()
    @spec delete_scheduled_message_params(map()) :: map()
    @spec ephemeral_message_params(map()) :: map()
    @spec get_reactions_params(map()) :: map()
    @spec invite_conversation_params(map()) :: map()
    @spec kick_conversation_params(map()) :: map()
    @spec list_channels_params(map()) :: map()
    @spec list_users_params(map()) :: map()
    @spec lookup_user_by_email_params(map()) :: map()
    @spec maybe_join_users(map()) :: map()
    @spec open_conversation_params(map()) :: map()
    @spec pin_list_params(map()) :: map()
    @spec pin_params(map()) :: map()
    @spec reaction_params(map()) :: map()
    @spec rename_conversation_params(map()) :: map()
    @spec scheduled_message_params(map()) :: map()
    @spec search_messages_params(map()) :: map()
    @spec search_params(map()) :: map()
    @spec share_file_params(map()) :: map()
    @spec team_info_params(map()) :: map()
    @spec thread_replies_params(map()) :: map()
    @spec unarchive_conversation_params(map()) :: map()
    @spec upload_url_params(map(), binary()) :: map()
    @spec user_info_params(map()) :: map()
  end

  public_api Jido.Connect.Slack.Client.Pins do
    @spec add_pin(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_pins(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec remove_pin(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Presence do
    @spec clear_status(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_presence(String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_emoji(String.t()) :: {:error, term()} | {:ok, map()}
    @spec set_presence(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec set_status(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Reactions do
    @spec add_reaction(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_reactions(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec remove_reaction(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.ReadState do
    @spec list_unread_messages(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec mark_conversation_read(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client.Response do
    @function invited_users: 2
    @function normalize_pinned_item: 1
    @function reactions_target: 2
    @spec handle_add_pin_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_add_reaction_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_archive_conversation_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_channel_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_complete_upload_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_conversation_history_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_conversation_info_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_conversation_members_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_create_channel_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_delete_file_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_delete_message_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_delete_scheduled_message_response(term(), map()) ::
            {:error, term()} | {:ok, map()}
    @spec handle_ephemeral_message_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_error_response(term()) :: {:error, term()}
    @spec handle_file_content_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_get_reactions_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_invite_conversation_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_kick_conversation_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_lookup_user_by_email_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_map_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_message_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_open_conversation_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_pin_list_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_remove_pin_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_remove_reaction_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_rename_conversation_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_scheduled_message_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_files_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_messages_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_share_file_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_team_info_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_thread_replies_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_unarchive_conversation_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_upload_url_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_info_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec normalize_invite_errors(list()) :: [map()]
    @spec normalize_post_at(term()) :: integer() | nil
    @spec search_total_count(map()) :: nil | non_neg_integer()
    @spec target_reactions(map()) :: list()
  end

  public_api Jido.Connect.Slack.Client.Transport do
    @spec base_url() :: String.t()
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec post_file_content(term(), term()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, term()}
    @spec provider_error(term(), keyword()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Slack.Client.Users do
    @spec list_users(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec lookup_user_by_email(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec user_info(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.Client do
    @function add_pin: 2
    @function add_reaction: 2
    @function archive_conversation: 2
    @function auth_test: 1
    @function clear_status: 2
    @function create_channel: 2
    @function delete_file: 2
    @function delete_message: 2
    @function delete_scheduled_message: 2
    @function get_conversation_history: 2
    @function get_conversation_info: 2
    @function get_presence: 1
    @function get_reactions: 2
    @function get_thread_replies: 2
    @function invite_conversation: 2
    @function kick_conversation: 2
    @function list_channels: 2
    @function list_conversation_members: 2
    @function list_emoji: 1
    @function list_pins: 2
    @function list_unread_messages: 2
    @function list_users: 2
    @function lookup_user_by_email: 2
    @function mark_conversation_read: 2
    @function open_conversation: 2
    @function post_ephemeral: 2
    @function post_message: 2
    @function remove_pin: 2
    @function remove_reaction: 2
    @function rename_conversation: 2
    @function schedule_message: 2
    @function search_files: 2
    @function search_messages: 2
    @function set_presence: 2
    @function set_status: 2
    @function share_file: 2
    @function team_info: 2
    @function unarchive_conversation: 2
    @function update_message: 2
    @function upload_file: 2
    @function user_info: 2
  end

  public_api Jido.Connect.Slack.Interactivity do
    @function normalize_signal: 1
    @function verify_delivery: 3
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec verify_delivery(binary(), map(), String.t() | nil, keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, Jido.Connect.WebhookDelivery.t()}
  end

  public_api Jido.Connect.Slack.Message do
    @spec conversation_types() :: [String.t()]
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct app_id: :optional,
            attachments: :optional,
            blocks: :optional,
            bot_id: :optional,
            channel: :required,
            conversation_type: :required,
            edited: :optional,
            files: :optional,
            subtype: :optional,
            text: :optional,
            thread_ts: :optional,
            ts: :required,
            user: :optional
    @type t() :: %Jido.Connect.Slack.Message{
            app_id: binary() | nil | nil,
            attachments: [map()] | nil | nil,
            blocks: [map()] | nil | nil,
            bot_id: binary() | nil | nil,
            channel: binary(),
            conversation_type: binary(),
            edited: %{optional(:user) => binary() | nil, ts: binary()} | nil | nil,
            files: [map()] | nil | nil,
            subtype: binary() | nil | nil,
            text: binary() | nil | nil,
            thread_ts: binary() | nil | nil,
            ts: binary(),
            user: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Slack.MessageChange do
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec subtypes() :: [String.t()]
    @struct app_id: :optional,
            bot_id: :optional,
            channel: :required,
            channel_type: :optional,
            edited_ts: :optional,
            editor: :optional,
            event_id: :required,
            event_ts: :optional,
            notification_ts: :optional,
            subtype: :required,
            team_id: :required,
            text: :optional,
            thread_ts: :optional,
            ts: :required,
            user: :optional,
            view: :optional,
            viewer: :optional
    @type t() :: %Jido.Connect.Slack.MessageChange{
            app_id: binary() | nil | nil,
            bot_id: binary() | nil | nil,
            channel: binary(),
            channel_type: binary() | nil | nil,
            edited_ts: binary() | nil | nil,
            editor: binary() | nil | nil,
            event_id: binary(),
            event_ts: binary() | nil | nil,
            notification_ts: binary() | nil | nil,
            subtype: binary(),
            team_id: binary(),
            text: binary() | nil | nil,
            thread_ts: binary() | nil | nil,
            ts: binary(),
            user: binary() | nil | nil,
            view: binary() | nil | nil,
            viewer: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Slack.OAuth do
    @function bot_credential_lease: 2
    @function exchange_code: 1
    @function user_credential_lease: 2
    @spec authorize_url(keyword()) :: String.t()
    @spec bot_credential_lease(map(), map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec exchange_code(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec user_credential_lease(map(), map(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Slack.ScopeResolver do
    @spec required_scopes(map(), map(), term()) :: [String.t()]
  end

  public_api Jido.Connect.Slack.Webhook do
    @function normalize_event: 1
    @function normalize_signal: 1
    @function normalize_signal: 2
    @function parse_headers: 1
    @function verify_delivery: 3
    @function verify_delivery: 4
    @function verify_request: 3
    @function verify_request: 4
    @function verify_signature: 3
    @function verify_signature: 4
    @spec url_verification_challenge(term()) :: {:error, term()} | {:ok, String.t()}
  end

  public_api Jido.Connect.Slack do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end

  public_api Mix.Tasks.Jido.Connect.Slack.App.ManifestUrl do
  end
end
