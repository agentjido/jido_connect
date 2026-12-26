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
    @function archive_conversation: 2
    @function create_channel: 2
    @function get_conversation_history: 2
    @function get_conversation_info: 2
    @function invite_conversation: 2
    @function kick_conversation: 2
    @function list_channels: 2
    @function list_conversation_members: 2
    @function open_conversation: 2
    @function rename_conversation: 2
    @function unarchive_conversation: 2
  end

  public_api Jido.Connect.Slack.Client.Files do
    @function delete_file: 2
    @function search_files: 2
    @function share_file: 2
    @function upload_file: 2
  end

  public_api Jido.Connect.Slack.Client.Identity do
    @function auth_test: 1
    @function team_info: 2
  end

  public_api Jido.Connect.Slack.Client.Messages do
    @function delete_message: 2
    @function delete_scheduled_message: 2
    @function get_thread_replies: 2
    @function post_ephemeral: 2
    @function post_message: 2
    @function schedule_message: 2
    @function search_messages: 2
    @function update_message: 2
  end

  public_api Jido.Connect.Slack.Client.Normalizer do
    @function normalize_channel: 1
    @function normalize_conversation: 1
    @function normalize_history_message: 2
    @function normalize_profile: 1
    @function normalize_user: 1
    @function normalize_user_info: 1
  end

  public_api Jido.Connect.Slack.Client.Params do
    @function archive_conversation_params: 1
    @function complete_upload_params: 2
    @function conversation_history_params: 1
    @function conversation_info_params: 1
    @function conversation_members_params: 1
    @function create_channel_params: 1
    @function delete_file_params: 1
    @function delete_scheduled_message_params: 1
    @function ephemeral_message_params: 1
    @function get_reactions_params: 1
    @function invite_conversation_params: 1
    @function kick_conversation_params: 1
    @function list_channels_params: 1
    @function list_users_params: 1
    @function lookup_user_by_email_params: 1
    @function maybe_join_users: 1
    @function open_conversation_params: 1
    @function pin_list_params: 1
    @function pin_params: 1
    @function reaction_params: 1
    @function rename_conversation_params: 1
    @function scheduled_message_params: 1
    @function search_messages_params: 1
    @function search_params: 1
    @function share_file_params: 1
    @function team_info_params: 1
    @function thread_replies_params: 1
    @function unarchive_conversation_params: 1
    @function upload_url_params: 2
    @function user_info_params: 1
  end

  public_api Jido.Connect.Slack.Client.Pins do
    @function add_pin: 2
    @function list_pins: 2
    @function remove_pin: 2
  end

  public_api Jido.Connect.Slack.Client.Presence do
    @function clear_status: 2
    @function get_presence: 1
    @function list_emoji: 1
    @function set_presence: 2
    @function set_status: 2
  end

  public_api Jido.Connect.Slack.Client.Reactions do
    @function add_reaction: 2
    @function get_reactions: 2
    @function remove_reaction: 2
  end

  public_api Jido.Connect.Slack.Client.ReadState do
    @function list_unread_messages: 2
    @function mark_conversation_read: 2
  end

  public_api Jido.Connect.Slack.Client.Response do
    @function handle_add_pin_response: 2
    @function handle_add_reaction_response: 2
    @function handle_archive_conversation_response: 2
    @function handle_channel_list_response: 1
    @function handle_complete_upload_response: 2
    @function handle_conversation_history_response: 2
    @function handle_conversation_info_response: 2
    @function handle_conversation_members_response: 2
    @function handle_create_channel_response: 1
    @function handle_delete_file_response: 2
    @function handle_delete_message_response: 1
    @function handle_delete_scheduled_message_response: 2
    @function handle_ephemeral_message_response: 2
    @function handle_error_response: 1
    @function handle_file_content_response: 1
    @function handle_get_reactions_response: 2
    @function handle_invite_conversation_response: 2
    @function handle_kick_conversation_response: 2
    @function handle_lookup_user_by_email_response: 1
    @function handle_map_response: 1
    @function handle_message_response: 1
    @function handle_open_conversation_response: 1
    @function handle_pin_list_response: 2
    @function handle_remove_pin_response: 2
    @function handle_remove_reaction_response: 2
    @function handle_rename_conversation_response: 1
    @function handle_scheduled_message_response: 1
    @function handle_search_files_response: 1
    @function handle_search_messages_response: 1
    @function handle_share_file_response: 2
    @function handle_team_info_response: 1
    @function handle_thread_replies_response: 2
    @function handle_unarchive_conversation_response: 2
    @function handle_upload_url_response: 1
    @function handle_user_info_response: 1
    @function handle_user_list_response: 1
    @function invited_users: 2
    @function normalize_invite_errors: 1
    @function normalize_pinned_item: 1
    @function normalize_post_at: 1
    @function reactions_target: 2
    @function search_total_count: 1
    @function target_reactions: 1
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
    @function list_users: 2
    @function lookup_user_by_email: 2
    @function user_info: 2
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
    @function authorize_url: 1
    @function bot_credential_lease: 2
    @function bot_credential_lease: 3
    @function exchange_code: 1
    @function exchange_code: 2
    @function user_credential_lease: 2
    @function user_credential_lease: 3
  end

  public_api Jido.Connect.Slack.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Slack.Webhook do
    @function normalize_event: 1
    @function normalize_signal: 1
    @function normalize_signal: 2
    @function parse_headers: 1
    @function url_verification_challenge: 1
    @function verify_delivery: 3
    @function verify_delivery: 4
    @function verify_request: 3
    @function verify_request: 4
    @function verify_signature: 3
    @function verify_signature: 4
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
