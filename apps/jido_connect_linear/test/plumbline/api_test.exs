defmodule JidoConnectLinear.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Linear.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Linear.Client.Normalizer do
    @spec action_issue(Jido.Connect.Linear.Issue.t()) :: map()
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.Comment.t()}
    @spec issue(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.Issue.t()}
    @spec label(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.Label.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.Pagination.t()}
    @spec state(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.State.t()}
    @spec team(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.Team.t()}
    @spec user(map()) :: {:error, term()} | {:ok, Jido.Connect.Linear.User.t()}
  end

  public_api Jido.Connect.Linear.Client.Response do
    @spec handle_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comments_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_graphql_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_create_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_search_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_update_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_team_get_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_team_list_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Linear.Client.Transport do
    @function graphql: 2
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec graphql(Req.Request.t(), String.t(), map() | nil) :: term()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t() | {:api_key | :oauth2, String.t()}, keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Linear.Client do
    @function get_issue: 2
    @function get_team: 2
    @function list_comments: 2
    @function list_teams: 1
    @function search_issues: 2
    @spec add_comment(String.t(), String.t(), String.t() | {:api_key | :oauth2, String.t()}) ::
            {:error, term()} | {:ok, map()}
    @spec create_issue(map(), String.t() | {:api_key | :oauth2, String.t()}) ::
            {:error, term()} | {:ok, map()}
    @spec credential_token(map()) :: nil | {:api_key | :oauth2, String.t()}
    @spec get_issue(String.t(), String.t() | {:api_key | :oauth2, String.t()}, keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec get_team(String.t(), String.t() | {:api_key | :oauth2, String.t()}, keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec list_comments(String.t(), String.t() | {:api_key | :oauth2, String.t()}, keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec list_teams(String.t() | {:api_key | :oauth2, String.t()}, keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec resolve(map()) :: module()
    @spec search_issues(map(), String.t() | {:api_key | :oauth2, String.t()}, keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec update_issue(String.t(), map(), String.t() | {:api_key | :oauth2, String.t()}) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Linear.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct author: :optional,
            body: :optional,
            created_at: :optional,
            id: :required,
            metadata: :optional,
            parent_id: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Linear.Comment{
            author:
              %Jido.Connect.Linear.User{
                active: boolean() | nil | nil,
                avatar_url: binary() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            body: binary() | nil | nil,
            created_at: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            parent_id: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.Issue do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct assignee: :optional,
            created_at: :optional,
            creator: :optional,
            description: :optional,
            due_date: :optional,
            estimate: :optional,
            id: :required,
            identifier: :optional,
            labels: :optional,
            metadata: :optional,
            priority: :optional,
            priority_label: :optional,
            state: :optional,
            team: :optional,
            title: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Linear.Issue{
            assignee:
              %Jido.Connect.Linear.User{
                active: boolean() | nil | nil,
                avatar_url: binary() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            created_at: binary() | nil | nil,
            creator:
              %Jido.Connect.Linear.User{
                active: boolean() | nil | nil,
                avatar_url: binary() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            description: binary() | nil | nil,
            due_date: binary() | nil | nil,
            estimate: nil | nil | number(),
            id: binary(),
            identifier: binary() | nil | nil,
            labels: [
              %Jido.Connect.Linear.Label{
                color: binary() | nil | nil,
                description: binary() | nil | nil,
                id: binary(),
                is_group: boolean() | nil | nil,
                metadata: map(),
                name: binary() | nil | nil,
                parent: map() | nil | nil
              }
            ],
            metadata: map(),
            priority: map() | nil | nil,
            priority_label: binary() | nil | nil,
            state:
              %Jido.Connect.Linear.State{
                color: binary() | nil | nil,
                description: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil,
                type: binary() | nil | nil
              }
              | nil
              | nil,
            team:
              %Jido.Connect.Linear.Team{
                color: binary() | nil | nil,
                description: binary() | nil | nil,
                icon: binary() | nil | nil,
                id: binary(),
                key: binary(),
                lead:
                  %Jido.Connect.Linear.User{
                    active: boolean() | nil | nil,
                    avatar_url: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    email: binary() | nil | nil,
                    id: binary(),
                    metadata: map(),
                    name: binary() | nil | nil
                  }
                  | nil
                  | nil,
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            title: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.Label do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct color: :optional,
            description: :optional,
            id: :required,
            is_group: :optional,
            metadata: :optional,
            name: :optional,
            parent: :optional
    @type t() :: %Jido.Connect.Linear.Label{
            color: binary() | nil | nil,
            description: binary() | nil | nil,
            id: binary(),
            is_group: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            parent: map() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.OAuth do
    @function authorize_url: 1
    @function exchange_code: 1
    @function exchange_code: 2
    @function refresh_token: 1
    @function refresh_token: 2
  end

  public_api Jido.Connect.Linear.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct end_cursor: :optional,
            has_next_page: :optional,
            metadata: :optional,
            total_count: :optional
    @type t() :: %Jido.Connect.Linear.Pagination{
            end_cursor: binary() | nil | nil,
            has_next_page: boolean() | nil | nil,
            metadata: map(),
            total_count: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Linear.State do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct color: :optional,
            description: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Linear.State{
            color: binary() | nil | nil,
            description: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.Team do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct color: :optional,
            description: :optional,
            icon: :optional,
            id: :required,
            key: :required,
            lead: :optional,
            metadata: :optional,
            name: :optional
    @type t() :: %Jido.Connect.Linear.Team{
            color: binary() | nil | nil,
            description: binary() | nil | nil,
            icon: binary() | nil | nil,
            id: binary(),
            key: binary(),
            lead:
              %Jido.Connect.Linear.User{
                active: boolean() | nil | nil,
                avatar_url: binary() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            metadata: map(),
            name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active: :optional,
            avatar_url: :optional,
            display_name: :optional,
            email: :optional,
            id: :required,
            metadata: :optional,
            name: :optional
    @type t() :: %Jido.Connect.Linear.User{
            active: boolean() | nil | nil,
            avatar_url: binary() | nil | nil,
            display_name: binary() | nil | nil,
            email: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Linear.Webhook do
    @spec compute_signature(raw_body :: String.t(), signing_secret :: String.t()) :: String.t()
    @spec issue_identifier(map()) :: String.t() | nil
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec supported_actions() :: [String.t()]
    @spec supported_comment_actions() :: [String.t()]
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Linear do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
