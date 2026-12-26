defmodule JidoConnectGoogleCalendar.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Calendar.AclRule do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct acl_rule_id: :required,
            calendar_id: :optional,
            etag: :optional,
            kind: :optional,
            metadata: :optional,
            role: :optional,
            scope_type: :optional,
            scope_value: :optional
    @type t() :: %Jido.Connect.Google.Calendar.AclRule{
            acl_rule_id: binary(),
            calendar_id: binary() | nil | nil,
            etag: binary() | nil | nil,
            kind: binary() | nil | nil,
            metadata: map(),
            role: binary() | nil | nil,
            scope_type: binary() | nil | nil,
            scope_value: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Calendar.Attendee do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct additional_guests: :optional,
            comment: :optional,
            display_name: :optional,
            email: :required,
            metadata: :optional,
            optional?: :optional,
            organizer?: :optional,
            resource?: :optional,
            response_status: :optional,
            self?: :optional
    @type t() :: %Jido.Connect.Google.Calendar.Attendee{
            additional_guests: integer(),
            comment: binary() | nil | nil,
            display_name: binary() | nil | nil,
            email: binary(),
            metadata: map(),
            optional?: boolean(),
            organizer?: boolean(),
            resource?: boolean(),
            response_status: binary() | nil | nil,
            self?: boolean()
          }
  end

  public_api Jido.Connect.Google.Calendar.Availability do
    @function candidate_windows: 2
  end

  public_api Jido.Connect.Google.Calendar.Calendar do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct access_role: :optional,
            auto_accept_invitations?: :optional,
            background_color: :optional,
            calendar_id: :required,
            color_id: :optional,
            conference_properties: :optional,
            data_owner: :optional,
            default_reminders: :optional,
            deleted?: :optional,
            description: :optional,
            etag: :optional,
            foreground_color: :optional,
            hidden?: :optional,
            kind: :optional,
            location: :optional,
            metadata: :optional,
            notification_settings: :optional,
            primary?: :optional,
            selected?: :optional,
            summary: :optional,
            summary_override: :optional,
            time_zone: :optional
    @type t() :: %Jido.Connect.Google.Calendar.Calendar{
            access_role: binary() | nil | nil,
            auto_accept_invitations?: boolean() | nil | nil,
            background_color: binary() | nil | nil,
            calendar_id: binary(),
            color_id: binary() | nil | nil,
            conference_properties: map(),
            data_owner: binary() | nil | nil,
            default_reminders: [map()],
            deleted?: boolean(),
            description: binary() | nil | nil,
            etag: binary() | nil | nil,
            foreground_color: binary() | nil | nil,
            hidden?: boolean(),
            kind: binary() | nil | nil,
            location: binary() | nil | nil,
            metadata: map(),
            notification_settings: map(),
            primary?: boolean(),
            selected?: boolean(),
            summary: binary() | nil | nil,
            summary_override: binary() | nil | nil,
            time_zone: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Calendar.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec manager() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec scheduler() :: Jido.Connect.Catalog.Pack.t()
    @spec watch() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Calendar.Channel do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct address: :optional,
            channel_id: :required,
            expiration: :optional,
            kind: :optional,
            metadata: :optional,
            params: :optional,
            resource_id: :optional,
            resource_uri: :optional,
            token: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Google.Calendar.Channel{
            address: binary() | nil | nil,
            channel_id: binary(),
            expiration: binary() | nil | nil,
            kind: binary() | nil | nil,
            metadata: map(),
            params: map(),
            resource_id: binary() | nil | nil,
            resource_uri: binary() | nil | nil,
            token: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Calendar.Client.Acl do
    @spec create_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec patch_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec watch_acl(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.CalendarList do
    @spec create_calendar_list_entry(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_calendar_list_entry(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_calendar_list_entry(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_calendars(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec patch_calendar_list_entry(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_calendar_list_entry(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec watch_calendar_list(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Calendars do
    @spec clear_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec patch_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_calendar(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Channels do
    @spec stop_channel(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Events do
    @spec create_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_event_instances(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_events(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec move_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec watch_events(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.FreeBusy do
    @spec query_free_busy(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Params do
    @function destination_calendar_id: 1
    @spec acl_mutation_params(map()) :: map()
    @spec acl_rule_body(map()) :: map()
    @spec calendar_body(map()) :: map()
    @spec calendar_list_entry_body(map()) :: map()
    @spec calendar_list_mutation_params(map()) :: map()
    @spec default_calendar_fields() :: String.t()
    @spec default_event_fields() :: String.t()
    @spec delete_event_params(map()) :: map()
    @spec event_create_body(map()) :: map()
    @spec event_instances_params(map()) :: map()
    @spec event_move_params(map()) :: map()
    @spec event_mutation_params(map()) :: map()
    @spec event_update_body(map()) :: map()
    @spec free_busy_body(map()) :: map()
    @spec get_acl_params(map()) :: map()
    @spec get_calendar_params(map()) :: map()
    @spec get_event_params(map()) :: map()
    @spec list_acl_params(map()) :: map()
    @spec list_calendars_params(map()) :: map()
    @spec list_events_params(map()) :: map()
    @spec stop_channel_body(map()) :: map()
    @spec watch_channel_body(map()) :: map()
    @spec watch_events_params(map()) :: map()
  end

  public_api Jido.Connect.Google.Calendar.Client.Response do
    @spec handle_acl_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_acl_list_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_acl_rule_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_calendar_clear_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_calendar_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_calendar_list_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_calendar_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_calendar_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_channel_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_channel_stop_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_event_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_event_list_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_event_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_free_busy_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Settings do
    @spec watch_settings(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec base_url() :: String.t()
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Calendar.Client do
    @function clear_calendar: 2
    @function create_acl: 2
    @function create_calendar: 2
    @function create_calendar_list_entry: 2
    @function create_event: 2
    @function delete_acl: 2
    @function delete_calendar: 2
    @function delete_calendar_list_entry: 2
    @function delete_event: 2
    @function get_acl: 2
    @function get_calendar: 2
    @function get_calendar_list_entry: 2
    @function get_event: 2
    @function list_acl: 2
    @function list_calendars: 2
    @function list_event_instances: 2
    @function list_events: 2
    @function move_event: 2
    @function patch_acl: 2
    @function patch_calendar: 2
    @function patch_calendar_list_entry: 2
    @function query_free_busy: 2
    @function stop_channel: 2
    @function update_acl: 2
    @function update_calendar: 2
    @function update_calendar_list_entry: 2
    @function update_event: 2
    @function watch_acl: 2
    @function watch_calendar_list: 2
    @function watch_events: 2
    @function watch_settings: 2
  end

  public_api Jido.Connect.Google.Calendar.Event do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct all_day?: :optional,
            attachments: :optional,
            attendees: :optional,
            attendees_omitted?: :optional,
            calendar_id: :optional,
            conference_data: :optional,
            created: :optional,
            creator: :optional,
            description: :optional,
            end: :optional,
            end_time_zone: :optional,
            etag: :optional,
            event_id: :required,
            event_type: :optional,
            extended_properties: :optional,
            hangout_link: :optional,
            html_link: :optional,
            i_cal_uid: :optional,
            location: :optional,
            metadata: :optional,
            organizer: :optional,
            original_start: :optional,
            recurrence: :optional,
            recurring_event_id: :optional,
            reminders: :optional,
            sequence: :optional,
            start: :optional,
            start_time_zone: :optional,
            status: :optional,
            summary: :optional,
            transparency: :optional,
            updated: :optional,
            visibility: :optional
    @type t() :: %Jido.Connect.Google.Calendar.Event{
            all_day?: boolean(),
            attachments: [map()],
            attendees: [
              %Jido.Connect.Google.Calendar.Attendee{
                additional_guests: integer(),
                comment: binary() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary(),
                metadata: map(),
                optional?: boolean(),
                organizer?: boolean(),
                resource?: boolean(),
                response_status: binary() | nil | nil,
                self?: boolean()
              }
            ],
            attendees_omitted?: boolean(),
            calendar_id: binary() | nil | nil,
            conference_data: map() | nil | nil,
            created: binary() | nil | nil,
            creator: map() | nil | nil,
            description: binary() | nil | nil,
            end: binary() | nil | nil,
            end_time_zone: binary() | nil | nil,
            etag: binary() | nil | nil,
            event_id: binary(),
            event_type: binary() | nil | nil,
            extended_properties: map(),
            hangout_link: binary() | nil | nil,
            html_link: binary() | nil | nil,
            i_cal_uid: binary() | nil | nil,
            location: binary() | nil | nil,
            metadata: map(),
            organizer: map() | nil | nil,
            original_start: binary() | nil | nil,
            recurrence: [binary()],
            recurring_event_id: binary() | nil | nil,
            reminders: map(),
            sequence: integer() | nil | nil,
            start: binary() | nil | nil,
            start_time_zone: binary() | nil | nil,
            status: binary() | nil | nil,
            summary: binary() | nil | nil,
            transparency: binary() | nil | nil,
            updated: binary() | nil | nil,
            visibility: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Calendar.FreeBusy do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct busy: :optional,
            calendars: :optional,
            errors: :optional,
            groups: :optional,
            metadata: :optional,
            time_max: :required,
            time_min: :required
    @type t() :: %Jido.Connect.Google.Calendar.FreeBusy{
            busy: [map()],
            calendars: map(),
            errors: [map()],
            groups: map(),
            metadata: map(),
            time_max: binary(),
            time_min: binary()
          }
  end

  public_api Jido.Connect.Google.Calendar.Normalizer do
    @function acl_rule: 1
    @function event: 1
    @spec acl_rule(map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Calendar.AclRule.t()}
    @spec attendee(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Calendar.Attendee.t()}
    @spec calendar(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Calendar.Calendar.t()}
    @spec channel(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Calendar.Channel.t()}
    @spec event(map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Calendar.Event.t()}
    @spec free_busy(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Calendar.FreeBusy.t()}
  end

  public_api Jido.Connect.Google.Calendar.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Calendar.Webhook do
    @function normalize_channel_notification: 1
    @spec normalize_channel_notification(list() | map(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t() | map()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Calendar do
    @function manager_pack: 0
    @function reader_pack: 0
    @function scheduler_pack: 0
    @function watch_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
