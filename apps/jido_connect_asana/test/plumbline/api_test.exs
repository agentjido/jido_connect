defmodule JidoConnectAsana.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Asana.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Asana.Client.Projects do
    @function list: 1
    @spec list(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client.Response do
    @spec handle_empty_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_project_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_story_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_story_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_task_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_user_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_workspace_list_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client.Stories do
    @function create: 3
    @function list: 2
    @spec create(String.t(), String.t(), map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client.Tasks do
    @function add_project: 3
    @function add_tag: 3
    @function create: 2
    @function get: 2
    @function list: 1
    @function remove_project: 3
    @function remove_tag: 3
    @function search: 2
    @function update: 3
    @spec add_project(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec add_tag(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec create(String.t(), map(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec get(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec remove_project(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec remove_tag(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec search(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec update(String.t(), String.t(), map(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Asana.Client.Users do
    @function get: 2
    @function list: 1
    @spec get(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client.Workspaces do
    @function list: 1
    @spec list(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Asana.Client do
    @function add_task_project: 3
    @function add_task_project: 4
    @function add_task_tag: 3
    @function add_task_tag: 4
    @function create_story: 3
    @function create_story: 4
    @function create_task: 2
    @function create_task: 3
    @function get_task: 2
    @function get_task: 3
    @function get_user: 2
    @function get_user: 3
    @function list_projects: 1
    @function list_projects: 2
    @function list_stories: 2
    @function list_stories: 3
    @function list_tasks: 1
    @function list_tasks: 2
    @function list_users: 1
    @function list_users: 2
    @function list_workspaces: 1
    @function list_workspaces: 2
    @function remove_task_project: 3
    @function remove_task_project: 4
    @function remove_task_tag: 3
    @function remove_task_tag: 4
    @function search_tasks: 2
    @function search_tasks: 3
    @function update_task: 3
    @function update_task: 4
    @spec credential_token(map()) :: String.t() | nil
    @spec resolve(map()) :: module()
  end

  public_api Jido.Connect.Asana.CustomField do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            description: :optional,
            enabled: :optional,
            enum_options: :optional,
            enum_value: :optional,
            gid: :required,
            metadata: :optional,
            multi_enum_values: :optional,
            name: :optional,
            number_value: :optional,
            precision: :optional,
            resource_subtype: :optional,
            resource_type: :optional,
            text_value: :optional,
            type: :optional,
            workspace_gid: :optional
    @type t() :: %Jido.Connect.Asana.CustomField{
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            enabled: boolean() | nil | nil,
            enum_options: [map()] | nil | nil,
            enum_value: map() | nil | nil,
            gid: binary(),
            metadata: map(),
            multi_enum_values: [map()] | nil | nil,
            name: binary() | nil | nil,
            number_value: nil | nil | number(),
            precision: integer() | nil | nil,
            resource_subtype: binary() | nil | nil,
            resource_type: binary() | nil | nil,
            text_value: binary() | nil | nil,
            type: binary() | nil | nil,
            workspace_gid: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Normalizer do
    @spec custom_field(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.CustomField.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Pagination.t()}
    @spec project(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Project.t()}
    @spec section(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Section.t()}
    @spec story(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Story.t()}
    @spec tag(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Tag.t()}
    @spec task(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Task.t()}
    @spec user(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.User.t()}
    @spec workspace(map()) :: {:error, term()} | {:ok, Jido.Connect.Asana.Workspace.t()}
  end

  public_api Jido.Connect.Asana.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct has_next: :optional,
            metadata: :optional,
            offset: :optional,
            path: :optional,
            uri: :optional
    @type t() :: %Jido.Connect.Asana.Pagination{
            has_next: boolean() | nil | nil,
            metadata: map(),
            offset: binary() | nil | nil,
            path: binary() | nil | nil,
            uri: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Project do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived: :optional,
            color: :optional,
            created_at: :optional,
            current_status: :optional,
            default_view: :optional,
            due_date: :optional,
            due_on: :optional,
            gid: :required,
            html_notes: :optional,
            metadata: :optional,
            modified_at: :optional,
            name: :optional,
            notes: :optional,
            owner_gid: :optional,
            public: :optional,
            resource_type: :optional,
            start_on: :optional,
            team_gid: :optional,
            workspace_gid: :optional
    @type t() :: %Jido.Connect.Asana.Project{
            archived: boolean() | nil | nil,
            color: binary() | nil | nil,
            created_at: binary() | nil | nil,
            current_status: binary() | nil | nil,
            default_view: binary() | nil | nil,
            due_date: binary() | nil | nil,
            due_on: binary() | nil | nil,
            gid: binary(),
            html_notes: binary() | nil | nil,
            metadata: map(),
            modified_at: binary() | nil | nil,
            name: binary() | nil | nil,
            notes: binary() | nil | nil,
            owner_gid: binary() | nil | nil,
            public: boolean() | nil | nil,
            resource_type: binary() | nil | nil,
            start_on: binary() | nil | nil,
            team_gid: binary() | nil | nil,
            workspace_gid: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.ScopeResolver do
    @spec required_scopes(term(), term(), term()) :: [String.t()]
  end

  public_api Jido.Connect.Asana.Section do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            gid: :required,
            metadata: :optional,
            modified_at: :optional,
            name: :optional,
            project_gid: :optional,
            resource_type: :optional
    @type t() :: %Jido.Connect.Asana.Section{
            created_at: binary() | nil | nil,
            gid: binary(),
            metadata: map(),
            modified_at: binary() | nil | nil,
            name: binary() | nil | nil,
            project_gid: binary() | nil | nil,
            resource_type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Story do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            created_by: :optional,
            gid: :required,
            html_text: :optional,
            is_pinned: :optional,
            liked: :optional,
            metadata: :optional,
            num_likes: :optional,
            project_gid: :optional,
            resource_subtype: :optional,
            resource_type: :optional,
            sticker_name: :optional,
            target_gid: :optional,
            target_resource_type: :optional,
            task_gid: :optional,
            text: :optional
    @type t() :: %Jido.Connect.Asana.Story{
            created_at: binary() | nil | nil,
            created_by: map() | nil | nil,
            gid: binary(),
            html_text: binary() | nil | nil,
            is_pinned: boolean() | nil | nil,
            liked: boolean() | nil | nil,
            metadata: map(),
            num_likes: integer() | nil | nil,
            project_gid: binary() | nil | nil,
            resource_subtype: binary() | nil | nil,
            resource_type: binary() | nil | nil,
            sticker_name: binary() | nil | nil,
            target_gid: binary() | nil | nil,
            target_resource_type: binary() | nil | nil,
            task_gid: binary() | nil | nil,
            text: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Tag do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct color: :optional,
            created_at: :optional,
            gid: :required,
            metadata: :optional,
            name: :optional,
            notes: :optional,
            resource_type: :optional,
            workspace_gid: :optional
    @type t() :: %Jido.Connect.Asana.Tag{
            color: binary() | nil | nil,
            created_at: binary() | nil | nil,
            gid: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            notes: binary() | nil | nil,
            resource_type: binary() | nil | nil,
            workspace_gid: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Task do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct assignee_gid: :optional,
            assignee_name: :optional,
            assignee_status: :optional,
            completed: :optional,
            completed_at: :optional,
            created_at: :optional,
            custom_fields: :optional,
            due_at: :optional,
            due_on: :optional,
            gid: :required,
            html_notes: :optional,
            metadata: :optional,
            modified_at: :optional,
            name: :optional,
            notes: :optional,
            num_hearts: :optional,
            num_likes: :optional,
            parent_gid: :optional,
            project_gids: :optional,
            resource_type: :optional,
            section_gid: :optional,
            start_at: :optional,
            start_on: :optional,
            tag_gids: :optional,
            workspace_gid: :optional
    @type t() :: %Jido.Connect.Asana.Task{
            assignee_gid: binary() | nil | nil,
            assignee_name: binary() | nil | nil,
            assignee_status: binary() | nil | nil,
            completed: boolean() | nil | nil,
            completed_at: binary() | nil | nil,
            created_at: binary() | nil | nil,
            custom_fields: map() | nil | nil,
            due_at: binary() | nil | nil,
            due_on: binary() | nil | nil,
            gid: binary(),
            html_notes: binary() | nil | nil,
            metadata: map(),
            modified_at: binary() | nil | nil,
            name: binary() | nil | nil,
            notes: binary() | nil | nil,
            num_hearts: integer() | nil | nil,
            num_likes: integer() | nil | nil,
            parent_gid: binary() | nil | nil,
            project_gids: [binary()],
            resource_type: binary() | nil | nil,
            section_gid: binary() | nil | nil,
            start_at: binary() | nil | nil,
            start_on: binary() | nil | nil,
            tag_gids: [binary()],
            workspace_gid: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct email: :optional,
            gid: :required,
            metadata: :optional,
            name: :optional,
            photo: :optional,
            resource_type: :optional,
            workspaces: :optional
    @type t() :: %Jido.Connect.Asana.User{
            email: binary() | nil | nil,
            gid: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            photo: map() | nil | nil,
            resource_type: binary() | nil | nil,
            workspaces: [map()] | nil | nil
          }
  end

  public_api Jido.Connect.Asana.Webhook do
    @spec compute_signature(raw_body :: String.t(), secret :: String.t()) :: String.t()
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Asana.Workspace do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct email_domains: :optional,
            gid: :required,
            is_organization: :optional,
            metadata: :optional,
            name: :optional,
            resource_type: :optional
    @type t() :: %Jido.Connect.Asana.Workspace{
            email_domains: [binary()] | nil | nil,
            gid: binary(),
            is_organization: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            resource_type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Asana do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
