defmodule JidoConnectThings.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Things.Area do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct deleted: :optional,
            entity_version: :optional,
            id: :required,
            last_server_index: :optional,
            position: :optional,
            state_complete: :optional,
            tag_ids: :optional,
            title: :optional,
            unknown_fields: :optional
    @type t() :: %Jido.Connect.Things.Area{
            deleted: boolean(),
            entity_version: binary(),
            id: binary(),
            last_server_index: integer(),
            position: integer() | nil | nil,
            state_complete: boolean(),
            tag_ids: [binary()],
            title: binary(),
            unknown_fields: map()
          }
  end

  public_api Jido.Connect.Things.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Things.ChecklistItem do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            deleted: :optional,
            entity_version: :optional,
            id: :required,
            last_server_index: :optional,
            modified_at: :optional,
            position: :optional,
            state_complete: :optional,
            status: :optional,
            stopped_at: :optional,
            task_id: :optional,
            title: :optional,
            unknown_fields: :optional
    @type t() :: %Jido.Connect.Things.ChecklistItem{
            created_at: DateTime.t() | nil | nil,
            deleted: boolean(),
            entity_version: binary(),
            id: binary(),
            last_server_index: integer(),
            modified_at: DateTime.t() | nil | nil,
            position: integer() | nil | nil,
            state_complete: boolean(),
            status: :canceled | :completed | :open,
            stopped_at: DateTime.t() | nil | nil,
            task_id: binary() | nil | nil,
            title: binary(),
            unknown_fields: map()
          }
  end

  public_api Jido.Connect.Things.Client.Transport do
    @function request: 3
  end

  public_api Jido.Connect.Things.Client do
    @function commit: 4
    @function from_runtime: 2
    @function from_runtime: 3
    @function history: 2
    @function history_page: 3
    @function production_endpoint: 0
    @function request: 4
    @function verify_account: 1
    @struct email: :required,
            endpoint: :required,
            expected_email: :required,
            password: :required,
            transport: :required,
            transport_injected?: :required
  end

  public_api Jido.Connect.Things.Identifier do
    @function decode: 1
    @function encode: 1
    @function new: 0
    @function validate: 1
    @type reason() :: :empty | :invalid_character | :non_canonical | :wrong_length
  end

  public_api Jido.Connect.Things.PreparedWrite do
    @function new: 2
    @function to_public_map: 1
    @function valid?: 1
    @struct action: :required, integrity_hash: :required, provider_plan: :required
    @type t() :: %Jido.Connect.Things.PreparedWrite{
            action: Jido.Connect.PreparedAction.t(),
            integrity_hash: String.t(),
            provider_plan: struct()
          }
  end

  public_api Jido.Connect.Things.Query do
    @function get: 2
    @function list: 2
    @function list: 3
    @function references: 2
    @function search: 2
    @function search: 3
  end

  public_api Jido.Connect.Things.ReadAdapter do
    @callback get_todo(String.t(), String.t(), non_neg_integer()) ::
                {:error, term()} | {:ok, map()}
    @callback list_open_inbox(String.t(), pos_integer()) :: {:error, term()} | {:ok, map()}
    @function get: 4
    @function list: 3
  end

  public_api Jido.Connect.Things.Reader do
    @function fetch_todo: 2
    @function list_open_inbox: 2
    @function load: 3
    @function load_state: 3
    @function load_state: 4
    @function snapshot: 1
    @function validate_read_state: 1
  end

  public_api Jido.Connect.Things.State do
    @function active_tasks: 1
    @function apply_page: 3
    @function bind_history: 2
    @function finish: 2
    @function new: 0
    @function task: 2
    @function write_safe_task: 2
    @struct areas: :required,
            checklist_items: :required,
            history_fingerprint: :required,
            issues: :required,
            last_server_index: :required,
            provider_head: :required,
            raw_events: :required,
            tags: :required,
            tasks: :required,
            tombstones: :required,
            write_safe?: :required
  end

  public_api Jido.Connect.Things.Tag do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct deleted: :optional,
            entity_version: :optional,
            id: :required,
            last_server_index: :optional,
            parent_ids: :optional,
            position: :optional,
            shortcut: :optional,
            state_complete: :optional,
            title: :optional,
            unknown_fields: :optional
    @type t() :: %Jido.Connect.Things.Tag{
            deleted: boolean(),
            entity_version: binary(),
            id: binary(),
            last_server_index: integer(),
            parent_ids: [binary()],
            position: integer() | nil | nil,
            shortcut: binary() | nil | nil,
            state_complete: boolean(),
            title: binary(),
            unknown_fields: map()
          }
  end

  public_api Jido.Connect.Things.Todo do
    @function concurrency_at: 1
    @function eligible_inbox?: 1
    @function to_public_map: 1
    @function visible_open_inbox?: 1
    @function write_safe?: 1
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct alarm_time_offset: :optional,
            area_ids: :optional,
            checklist_item_ids: :optional,
            created_at: :optional,
            deadline_at: :optional,
            deleted: :optional,
            entity_version: :optional,
            evening: :optional,
            heading_ids: :optional,
            id: :required,
            in_trash: :optional,
            last_server_index: :optional,
            modified_at: :optional,
            note_state: :optional,
            notes: :optional,
            position: :optional,
            project_ids: :optional,
            recurrence_marker_fields: :optional,
            recurrence_paused: :optional,
            recurrence_rule: :optional,
            recurrence_state_present: :optional,
            recurrence_template_ids: :optional,
            reminder_marker_fields: :optional,
            reminder_present: :optional,
            schedule: :optional,
            scheduled_at: :optional,
            state_complete: :optional,
            status: :required,
            stopped_at: :optional,
            tag_ids: :optional,
            title: :optional,
            today_position: :optional,
            today_reference_at: :optional,
            type: :required,
            unknown_fields: :optional
    @type t() :: %Jido.Connect.Things.Todo{
            alarm_time_offset: integer() | nil | nil,
            area_ids: [binary()],
            checklist_item_ids: [binary()],
            created_at: DateTime.t() | nil | nil,
            deadline_at: DateTime.t() | nil | nil,
            deleted: boolean(),
            entity_version: binary(),
            evening: boolean(),
            heading_ids: [binary()],
            id: binary(),
            in_trash: boolean(),
            last_server_index: integer(),
            modified_at: DateTime.t() | nil | nil,
            note_state: :complete | :incomplete,
            notes: binary(),
            position: integer() | nil | nil,
            project_ids: [binary()],
            recurrence_marker_fields: map(),
            recurrence_paused: boolean(),
            recurrence_rule: any() | nil | nil,
            recurrence_state_present: boolean(),
            recurrence_template_ids: [binary()],
            reminder_marker_fields: map(),
            reminder_present: boolean(),
            schedule: :anytime | :inbox | :someday | nil | nil,
            scheduled_at: DateTime.t() | nil | nil,
            state_complete: boolean(),
            status: :canceled | :completed | :open,
            stopped_at: DateTime.t() | nil | nil,
            tag_ids: [binary()],
            title: binary(),
            today_position: integer() | nil | nil,
            today_reference_at: DateTime.t() | nil | nil,
            type: :heading | :project | :task,
            unknown_fields: map()
          }
  end

  public_api Jido.Connect.Things.WriteWire do
    @function create: 4
    @function create_task: 4
    @function schema: 0
    @function update: 3
    @function update: 4
    @function verify: 1
  end

  public_api Jido.Connect.Things.Writer do
    @function commit: 4
    @function commit: 5
    @function prepare: 4
    @function prepare: 5
  end

  public_api Jido.Connect.Things do
    @function commit: 3
    @function inbox_destructive_pack: 0
    @function inbox_editor_pack: 0
    @function inbox_reader_pack: 0
    @function invoke: 3
    @function prepare: 3
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
