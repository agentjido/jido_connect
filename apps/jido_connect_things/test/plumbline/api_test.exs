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
    @spec request(atom(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Things.Client do
    @function from_runtime: 2
    @spec commit(t(), String.t(), non_neg_integer(), binary()) :: {:error, term()} | {:ok, map()}
    @spec from_runtime(map(), map(), keyword() | map()) :: {:error, term()} | {:ok, t()}
    @spec history(t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec history_page(t(), String.t(), non_neg_integer()) :: {:error, term()} | {:ok, map()}
    @spec production_endpoint() :: String.t()
    @spec request(t(), atom(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec verify_account(t()) :: {:error, term()} | {:ok, map()}
    @struct email: :required,
            endpoint: :required,
            expected_email: :required,
            password: :required,
            transport: :required,
            transport_injected?: :required
    @type t() :: %Jido.Connect.Things.Client{
            email: term(),
            endpoint: term(),
            expected_email: term(),
            password: term(),
            transport: term(),
            transport_injected?: term()
          }
  end

  public_api Jido.Connect.Things.Identifier do
    @spec decode(term()) :: {:error, term()} | {:ok, binary()}
    @spec encode(binary()) :: {:error, term()} | {:ok, String.t()}
    @spec new() :: String.t()
    @spec validate(term()) :: :ok | {:error, term()}
    @type reason() :: :empty | :invalid_character | :non_canonical | :wrong_length
  end

  public_api Jido.Connect.Things.PreparedWrite do
    @spec new(Jido.Connect.PreparedAction.t(), struct()) :: t()
    @spec to_public_map(t()) :: map()
    @spec valid?(term()) :: boolean()
    @struct action: :required, integrity_hash: :required, provider_plan: :required
    @type t() :: %Jido.Connect.Things.PreparedWrite{
            action: Jido.Connect.PreparedAction.t(),
            integrity_hash: String.t(),
            provider_plan: struct()
          }
  end

  public_api Jido.Connect.Things.Query do
    @function list: 2
    @function search: 2
    @spec get(Jido.Connect.Things.State.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list(Jido.Connect.Things.State.t(), map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec references(Jido.Connect.Things.State.t(), atom()) :: {:error, term()} | {:ok, map()}
    @spec search(Jido.Connect.Things.State.t(), map(), keyword()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Things.ReadAdapter do
    @callback get_todo(String.t(), String.t(), non_neg_integer()) ::
                {:error, term()} | {:ok, map()}
    @callback list_open_inbox(String.t(), pos_integer()) :: {:error, term()} | {:ok, map()}
    @spec get(function() | module(), String.t(), String.t(), non_neg_integer()) ::
            {:error, term()} | {:ok, map()}
    @spec list(function() | module(), String.t(), pos_integer()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Things.Reader do
    @function load_state: 3
    @spec fetch_todo(Jido.Connect.Things.Client.t(), String.t()) ::
            {:error, term()}
            | {:ok, Jido.Connect.Things.Todo.t(), Jido.Connect.Things.Client.Account.t(),
               Jido.Connect.Things.Client.History.t()}
    @spec list_open_inbox(Jido.Connect.Things.Client.t(), pos_integer()) ::
            {:error, term()} | {:ok, map()}
    @spec load(
            Jido.Connect.Things.Client.t(),
            Jido.Connect.Things.Client.Account.t(),
            Jido.Connect.Things.Client.History.t()
          ) :: {:error, term()} | {:ok, [Jido.Connect.Things.Todo.t()]}
    @spec load_state(
            Jido.Connect.Things.Client.t(),
            Jido.Connect.Things.Client.Account.t(),
            Jido.Connect.Things.Client.History.t(),
            keyword()
          ) :: {:error, term()} | {:ok, Jido.Connect.Things.State.t()}
    @spec snapshot(Jido.Connect.Things.Client.t()) ::
            {:error, term()}
            | {:ok, Jido.Connect.Things.Client.Account.t(),
               Jido.Connect.Things.Client.History.t()}
    @spec validate_read_state(Jido.Connect.Things.State.t()) :: :ok | {:error, term()}
  end

  public_api Jido.Connect.Things.State do
    @spec active_tasks(t()) :: [Jido.Connect.Things.Todo.t()]
    @spec apply_page(t(), list(), non_neg_integer()) :: {:error, term()} | {:ok, t()}
    @spec bind_history(t(), String.t()) :: t()
    @spec finish(t(), non_neg_integer()) :: {:error, term()} | {:ok, t()}
    @spec new() :: t()
    @spec task(t(), String.t()) :: Jido.Connect.Things.Todo.t() | nil
    @spec write_safe_task(t(), String.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Things.Todo.t()}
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
    @type t() :: %Jido.Connect.Things.State{
            areas: term(),
            checklist_items: term(),
            history_fingerprint: term(),
            issues: term(),
            last_server_index: term(),
            provider_head: term(),
            raw_events: term(),
            tags: term(),
            tasks: term(),
            tombstones: term(),
            write_safe?: term()
          }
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
    @spec concurrency_at(t()) :: DateTime.t() | nil
    @spec eligible_inbox?(t()) :: boolean()
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec to_public_map(t()) :: map()
    @spec visible_open_inbox?(t()) :: boolean()
    @spec write_safe?(t()) :: boolean()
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
    @spec create(String.t(), String.t(), String.t(), DateTime.t() | number()) ::
            {:error, term()} | {:ok, Jido.Connect.Things.WriteWire.Operation.t()}
    @spec create_task(String.t(), map(), DateTime.t() | number(), Date.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Things.WriteWire.Operation.t()}
    @spec schema() :: pos_integer()
    @spec update(String.t(), map(), DateTime.t() | number()) ::
            {:error, term()} | {:ok, Jido.Connect.Things.WriteWire.Operation.t()}
    @spec update(String.t(), map(), DateTime.t() | number(), Date.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Things.WriteWire.Operation.t()}
    @spec verify(Jido.Connect.Things.WriteWire.Operation.t()) :: :ok | {:error, term()}
  end

  public_api Jido.Connect.Things.Writer do
    @function commit: 4
    @function prepare: 4
    @spec commit(
            Jido.Connect.Things.Writer.Plan.t(),
            map(),
            Jido.Connect.Things.Client.t(),
            Jido.Connect.Connection.t(),
            keyword() | map()
          ) :: {:error, term()} | {:ok, map()}
    @spec prepare(
            String.t(),
            map(),
            Jido.Connect.Things.Client.t(),
            Jido.Connect.Connection.t(),
            keyword() | map()
          ) :: {:error, term()} | {:ok, Jido.Connect.Things.Writer.Plan.t()}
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
