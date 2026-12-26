defmodule JidoConnectGoogleTasks.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Tasks.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Tasks.Client.Response do
    @spec handle_task_clear_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_collection_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_list_delete_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_list_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Tasks.Client.TaskLists do
    @spec create_task_list(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_task_list(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_task_list(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_task_lists(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_task_list(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Tasks.Client.Tasks do
    @spec clear_tasks(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_task(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_task(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_task(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_tasks(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec move_task(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_task(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Tasks.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec tasks_base_url() :: String.t()
    @spec tasks_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Tasks.Client do
    @function clear_tasks: 2
    @function create_task: 2
    @function create_task_list: 2
    @function delete_task: 2
    @function delete_task_list: 2
    @function get_task: 2
    @function get_task_list: 2
    @function list_task_lists: 2
    @function list_tasks: 2
    @function move_task: 2
    @function update_task: 2
    @function update_task_list: 2
  end

  public_api Jido.Connect.Google.Tasks.Link do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional, link: :optional, metadata: :optional, type: :optional
    @type t() :: %Jido.Connect.Google.Tasks.Link{
            description: binary() | nil | nil,
            link: binary() | nil | nil,
            metadata: map(),
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Tasks.MutationResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional,
            operation: :optional,
            resource_id: :optional,
            resource_type: :optional,
            status: :optional
    @type t() :: %Jido.Connect.Google.Tasks.MutationResult{
            metadata: map(),
            operation: atom() | nil | nil,
            resource_id: binary() | nil | nil,
            resource_type: atom() | nil | nil,
            status: atom() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Tasks.Normalizer do
    @spec task(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Tasks.Task.t()}
    @spec task_list(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Tasks.TaskList.t()}
  end

  public_api Jido.Connect.Google.Tasks.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Tasks.Task do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct completed: :optional,
            deleted?: :optional,
            due: :optional,
            etag: :optional,
            hidden?: :optional,
            links: :optional,
            metadata: :optional,
            notes: :optional,
            parent: :optional,
            position: :optional,
            self_link: :optional,
            status: :optional,
            task_id: :required,
            task_list_id: :optional,
            title: :optional,
            updated: :optional,
            web_view_link: :optional
    @type t() :: %Jido.Connect.Google.Tasks.Task{
            completed: binary() | nil | nil,
            deleted?: boolean(),
            due: binary() | nil | nil,
            etag: binary() | nil | nil,
            hidden?: boolean(),
            links: [
              %Jido.Connect.Google.Tasks.Link{
                description: binary() | nil | nil,
                link: binary() | nil | nil,
                metadata: map(),
                type: binary() | nil | nil
              }
            ],
            metadata: map(),
            notes: binary() | nil | nil,
            parent: binary() | nil | nil,
            position: binary() | nil | nil,
            self_link: binary() | nil | nil,
            status: binary() | nil | nil,
            task_id: binary(),
            task_list_id: binary() | nil | nil,
            title: binary() | nil | nil,
            updated: binary() | nil | nil,
            web_view_link: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Tasks.TaskList do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct etag: :optional,
            metadata: :optional,
            self_link: :optional,
            task_list_id: :required,
            title: :optional,
            updated: :optional
    @type t() :: %Jido.Connect.Google.Tasks.TaskList{
            etag: binary() | nil | nil,
            metadata: map(),
            self_link: binary() | nil | nil,
            task_list_id: binary(),
            title: binary() | nil | nil,
            updated: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Tasks do
    @function destructive_pack: 0
    @function editor_pack: 0
    @function readonly_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
