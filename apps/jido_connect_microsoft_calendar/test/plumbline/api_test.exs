defmodule JidoConnectMicrosoftCalendar.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.MicrosoftCalendar.Attendee do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct address: :optional,
            metadata: :optional,
            name: :optional,
            status: :optional,
            type: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.Attendee{
            address: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            status: map() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.AvailabilityResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct availability_view: :optional,
            error: :optional,
            metadata: :optional,
            schedule_id: :optional,
            slots: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.AvailabilityResult{
            availability_view: binary() | nil | nil,
            error: map() | nil | nil,
            metadata: map(),
            schedule_id: binary() | nil | nil,
            slots: [map()]
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.Calendar do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct calendar_group_id: :optional,
            calendar_id: :required,
            can_edit: :optional,
            can_share: :optional,
            can_view_private_items: :optional,
            color: :optional,
            hex_color: :optional,
            is_default_calendar: :optional,
            is_shared: :optional,
            is_tallying_replies: :optional,
            metadata: :optional,
            name: :optional,
            owner: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.Calendar{
            calendar_group_id: binary() | nil | nil,
            calendar_id: binary(),
            can_edit: boolean() | nil | nil,
            can_share: boolean() | nil | nil,
            can_view_private_items: boolean() | nil | nil,
            color: binary() | nil | nil,
            hex_color: binary() | nil | nil,
            is_default_calendar: boolean() | nil | nil,
            is_shared: boolean() | nil | nil,
            is_tallying_replies: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            owner: map() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.CalendarGroup do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct calendar_count: :optional,
            change_key: :optional,
            class_id: :optional,
            group_id: :required,
            metadata: :optional,
            name: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.CalendarGroup{
            calendar_count: integer() | nil | nil,
            change_key: binary() | nil | nil,
            class_id: binary() | nil | nil,
            group_id: binary(),
            metadata: map(),
            name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec metadata() :: Jido.Connect.Catalog.Pack.t()
    @spec triage() :: Jido.Connect.Catalog.Pack.t()
    @spec write() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.MicrosoftCalendar.Event do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attendees: :optional,
            body_preview: :optional,
            body_summary: :optional,
            calendar_id: :optional,
            end: :optional,
            event_id: :required,
            has_attachments: :optional,
            i_cal_uid: :optional,
            is_all_day: :optional,
            is_cancelled: :optional,
            is_organizer: :optional,
            location: :optional,
            locations: :optional,
            metadata: :optional,
            online_meeting: :optional,
            online_meeting_url: :optional,
            organizer: :optional,
            recurrence: :optional,
            response_status: :optional,
            sensitivity: :optional,
            series_master_id: :optional,
            show_as: :optional,
            start: :optional,
            subject: :optional,
            transaction_id: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.Event{
            attendees: [map()],
            body_preview: binary() | nil | nil,
            body_summary: map(),
            calendar_id: binary() | nil | nil,
            end: map() | nil | nil,
            event_id: binary(),
            has_attachments: boolean() | nil | nil,
            i_cal_uid: binary() | nil | nil,
            is_all_day: boolean() | nil | nil,
            is_cancelled: boolean() | nil | nil,
            is_organizer: boolean() | nil | nil,
            location: map() | nil | nil,
            locations: [map()],
            metadata: map(),
            online_meeting: map() | nil | nil,
            online_meeting_url: binary() | nil | nil,
            organizer: map() | nil | nil,
            recurrence: map() | nil | nil,
            response_status: map() | nil | nil,
            sensitivity: binary() | nil | nil,
            series_master_id: binary() | nil | nil,
            show_as: binary() | nil | nil,
            start: map() | nil | nil,
            subject: binary() | nil | nil,
            transaction_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.FreeBusySlot do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct end: :optional, metadata: :optional, start: :optional, status: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.FreeBusySlot{
            end: map() | nil | nil,
            metadata: map(),
            start: map() | nil | nil,
            status: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.Location do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct address: :optional,
            coordinates: :optional,
            display_name: :optional,
            location_type: :optional,
            location_uri: :optional,
            metadata: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.Location{
            address: map() | nil | nil,
            coordinates: map() | nil | nil,
            display_name: binary() | nil | nil,
            location_type: binary() | nil | nil,
            location_uri: binary() | nil | nil,
            metadata: map()
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.Normalizer do
    @spec attendee(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.Attendee.t()}
    @spec availability_result(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.AvailabilityResult.t()}
    @spec calendar(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.Calendar.t()}
    @spec calendar_group(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.CalendarGroup.t()}
    @spec event(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.Event.t()}
    @spec freebusy_slot(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.FreeBusySlot.t()}
    @spec location(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.Location.t()}
    @spec normalize_list([map()], (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, [struct()]}
    @spec page(map(), (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, %{items: [struct()], next_link: String.t() | nil}}
    @spec recurrence(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftCalendar.Recurrence.t()}
  end

  public_api Jido.Connect.MicrosoftCalendar.Privacy do
    @function calendar_content_fields: 0
    @function personal_data_fields: 0
    @function raw_body_key?: 1
  end

  public_api Jido.Connect.MicrosoftCalendar.Recurrence do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional, pattern: :optional, range: :optional
    @type t() :: %Jido.Connect.MicrosoftCalendar.Recurrence{
            metadata: map(),
            pattern: map() | nil | nil,
            range: map() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftCalendar.ScopeResolver do
    @spec required_scopes(map(), map(), map()) :: [String.t()]
  end

  public_api Jido.Connect.MicrosoftCalendar do
    @function destructive_pack: 0
    @function metadata_pack: 0
    @function triage_pack: 0
    @function write_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
