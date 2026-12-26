defmodule JidoConnectJira.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Jira.CatalogPacks do
    @spec admin() :: Jido.Connect.Catalog.Pack.t()
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Jira.Client.Boards do
    @function list: 1
    @spec create(map(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec get(integer(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec list(Jido.Connect.Jira.Client.Request.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.Comments do
    @function list: 2
    @spec list(String.t(), Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.Filters do
    @function list: 1
    @spec create(map(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec get(integer(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec get_columns(integer(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list(Jido.Connect.Jira.Client.Request.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec replace_shares(integer(), map(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update(integer(), map(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update_columns(integer(), list(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.IssueLifecycle do
    @spec delete(String.t(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec list_transitions(String.t(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.IssueSearch do
    @function search: 2
    @spec default_fields() :: [String.t()]
    @spec search(String.t(), Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.Normalizer do
    @function issue: 1
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Comment.t()}
    @spec comment_map(Jido.Connect.Jira.Comment.t()) :: map()
    @spec field_schema(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.FieldSchema.t()}
    @spec issue(map(), keyword()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Issue.t()}
    @spec issue_map(Jido.Connect.Jira.Issue.t()) :: map()
    @spec normalize_issue(term()) :: map() | nil
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Pagination.t()}
    @spec project(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Project.t()}
    @spec status(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Status.t()}
    @spec transition(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.Transition.t()}
    @spec user(map()) :: {:error, term()} | {:ok, Jido.Connect.Jira.User.t()}
  end

  public_api Jido.Connect.Jira.Client.Plans do
    @function list: 1
    @spec archive(integer(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec create(map(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec duplicate(integer(), String.t(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec get(integer(), Jido.Connect.Jira.Client.Request.t()) :: {:error, term()} | {:ok, map()}
    @spec list(Jido.Connect.Jira.Client.Request.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec trash(integer(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec update(integer(), map(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Client.Request do
    @spec credential(t(), atom()) :: term()
    @spec from_runtime(map()) :: {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec issue_segment(String.t()) :: {:error, Jido.Connect.Error.error()} | {:ok, String.t()}
    @spec new(Jido.Connect.Connection.t(), map()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec url(t(), String.t()) :: String.t()
    @struct auth_profile: :required,
            connection: :required,
            credentials: :required,
            endpoint: :required
    @type t() :: %Jido.Connect.Jira.Client.Request{
            auth_profile: atom(),
            connection: Jido.Connect.Connection.t(),
            credentials: map(),
            endpoint: String.t()
          }
  end

  public_api Jido.Connect.Jira.Client.Response do
    @function handle_issue_response: 1
    @function handle_issue_search_response: 1
    @spec handle_assign_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_field_schema_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_create_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_response(term(), list() | nil) :: {:error, term()} | {:ok, map()}
    @spec handle_issue_search_response(term(), list() | nil) :: {:error, term()} | {:ok, map()}
    @spec handle_map_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_project_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_project_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_transition_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_update_response(term()) :: {:error, term()} | {:ok, map() | nil}
  end

  public_api Jido.Connect.Jira.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @function request: 1
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(Jido.Connect.Jira.Client.Request.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Jira.Client do
    @function archive_plan: 2
    @function create_board: 2
    @function create_filter: 2
    @function create_plan: 2
    @function delete_issue: 2
    @function duplicate_plan: 3
    @function get_board: 2
    @function get_filter: 2
    @function get_filter_columns: 2
    @function get_issue: 2
    @function get_plan: 2
    @function get_project: 2
    @function list_boards: 1
    @function list_boards: 2
    @function list_comments: 2
    @function list_comments: 3
    @function list_field_schemas: 1
    @function list_filters: 1
    @function list_filters: 2
    @function list_issue_transitions: 2
    @function list_plans: 1
    @function list_plans: 2
    @function list_projects: 1
    @function replace_filter_shares: 3
    @function request_context: 1
    @function search_issues: 2
    @function search_issues: 3
    @function transition_issue: 3
    @function trash_plan: 2
    @function update_filter: 3
    @function update_filter_columns: 3
    @function update_plan: 3
    @spec add_comment(String.t(), String.t(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec assign_issue(String.t(), String.t(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec create_issue(map(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
    @spec get_issue(String.t(), Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec get_project(String.t(), Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec list_field_schemas(Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec list_projects(Jido.Connect.Jira.Client.Request.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec resolve(map()) :: module()
    @spec transition_issue(
            String.t(),
            String.t(),
            Jido.Connect.Jira.Client.Request.t(),
            keyword()
          ) ::
            {:error, term()} | {:ok, map()}
    @spec update_issue(String.t(), map(), Jido.Connect.Jira.Client.Request.t()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct author: :optional,
            body: :optional,
            body_adf: :optional,
            body_adf_error: :optional,
            body_unsupported_nodes: :optional,
            created_at: :optional,
            id: :required,
            jsd_public: :optional,
            metadata: :optional,
            rendered_body: :optional,
            update_author: :optional,
            updated_at: :optional,
            url: :optional,
            visibility: :optional
    @type t() :: %Jido.Connect.Jira.Comment{
            author:
              %Jido.Connect.Jira.User{
                account_id: binary(),
                account_type: binary() | nil | nil,
                active: boolean() | nil | nil,
                avatar_urls: map() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                locale: binary() | nil | nil,
                metadata: map(),
                time_zone: binary() | nil | nil
              }
              | nil
              | nil,
            body: binary() | nil | nil,
            body_adf: map() | nil | nil,
            body_adf_error: binary() | nil | nil,
            body_unsupported_nodes: [binary()] | nil | nil,
            created_at: binary() | nil | nil,
            id: binary(),
            jsd_public: boolean() | nil | nil,
            metadata: map(),
            rendered_body: binary() | nil | nil,
            update_author:
              %Jido.Connect.Jira.User{
                account_id: binary(),
                account_type: binary() | nil | nil,
                active: boolean() | nil | nil,
                avatar_urls: map() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                locale: binary() | nil | nil,
                metadata: map(),
                time_zone: binary() | nil | nil
              }
              | nil
              | nil,
            updated_at: binary() | nil | nil,
            url: binary() | nil | nil,
            visibility: map() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.CommentPage do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct comments: :optional,
            is_last: :required,
            issue: :required,
            max_results: :required,
            metadata: :optional,
            next_start_at: :optional,
            start_at: :required,
            total: :required
    @type t() :: %Jido.Connect.Jira.CommentPage{
            comments: [
              %Jido.Connect.Jira.Comment{
                author:
                  %Jido.Connect.Jira.User{
                    account_id: binary(),
                    account_type: binary() | nil | nil,
                    active: boolean() | nil | nil,
                    avatar_urls: map() | nil | nil,
                    display_name: binary() | nil | nil,
                    email: binary() | nil | nil,
                    locale: binary() | nil | nil,
                    metadata: map(),
                    time_zone: binary() | nil | nil
                  }
                  | nil
                  | nil,
                body: binary() | nil | nil,
                body_adf: map() | nil | nil,
                body_adf_error: binary() | nil | nil,
                body_unsupported_nodes: [binary()] | nil | nil,
                created_at: binary() | nil | nil,
                id: binary(),
                jsd_public: boolean() | nil | nil,
                metadata: map(),
                rendered_body: binary() | nil | nil,
                update_author:
                  %Jido.Connect.Jira.User{
                    account_id: binary(),
                    account_type: binary() | nil | nil,
                    active: boolean() | nil | nil,
                    avatar_urls: map() | nil | nil,
                    display_name: binary() | nil | nil,
                    email: binary() | nil | nil,
                    locale: binary() | nil | nil,
                    metadata: map(),
                    time_zone: binary() | nil | nil
                  }
                  | nil
                  | nil,
                updated_at: binary() | nil | nil,
                url: binary() | nil | nil,
                visibility: map() | nil | nil
              }
            ],
            is_last: boolean(),
            issue: binary(),
            max_results: integer(),
            metadata: map(),
            next_start_at: integer() | nil | nil,
            start_at: integer(),
            total: integer()
          }
  end

  public_api Jido.Connect.Jira.FieldSchema do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct clause_names: :optional,
            custom: :optional,
            id: :required,
            key: :optional,
            metadata: :optional,
            name: :optional,
            navigable: :optional,
            orderable: :optional,
            schema: :optional,
            searchable: :optional
    @type t() :: %Jido.Connect.Jira.FieldSchema{
            clause_names: [binary()],
            custom: boolean() | nil | nil,
            id: binary(),
            key: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            navigable: boolean() | nil | nil,
            orderable: boolean() | nil | nil,
            schema: map() | nil | nil,
            searchable: boolean() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.Issue do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct assignee: :optional,
            components: :optional,
            created_at: :optional,
            description: :optional,
            description_adf_error: :optional,
            description_unsupported_nodes: :optional,
            due_date: :optional,
            fix_versions: :optional,
            id: :optional,
            issue_type: :optional,
            key: :required,
            labels: :optional,
            metadata: :optional,
            missing_fields: :optional,
            priority: :optional,
            project: :optional,
            reporter: :optional,
            resolution: :optional,
            status: :optional,
            summary: :optional,
            time_tracking: :optional,
            updated_at: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Jira.Issue{
            assignee:
              %Jido.Connect.Jira.User{
                account_id: binary(),
                account_type: binary() | nil | nil,
                active: boolean() | nil | nil,
                avatar_urls: map() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                locale: binary() | nil | nil,
                metadata: map(),
                time_zone: binary() | nil | nil
              }
              | nil
              | nil,
            components: [map()],
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            description_adf_error: binary() | nil | nil,
            description_unsupported_nodes: [binary()] | nil | nil,
            due_date: binary() | nil | nil,
            fix_versions: [map()],
            id: binary() | nil | nil,
            issue_type: map() | nil | nil,
            key: binary(),
            labels: [binary()],
            metadata: map(),
            missing_fields: [binary()],
            priority: map() | nil | nil,
            project: map() | nil | nil,
            reporter:
              %Jido.Connect.Jira.User{
                account_id: binary(),
                account_type: binary() | nil | nil,
                active: boolean() | nil | nil,
                avatar_urls: map() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                locale: binary() | nil | nil,
                metadata: map(),
                time_zone: binary() | nil | nil
              }
              | nil
              | nil,
            resolution: map() | nil | nil,
            status:
              %Jido.Connect.Jira.Status{
                category: map() | nil | nil,
                description: binary() | nil | nil,
                icon_url: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil,
            summary: binary() | nil | nil,
            time_tracking: map() | nil | nil,
            updated_at: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.OAuth do
    @function exchange_code: 1
    @function refresh_token: 1
    @spec authorize_url(keyword()) :: String.t()
    @spec exchange_code(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec refresh_token(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Jira.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct is_last: :optional,
            max_results: :optional,
            metadata: :optional,
            next_page_token: :optional,
            start_at: :optional,
            total: :optional
    @type t() :: %Jido.Connect.Jira.Pagination{
            is_last: boolean() | nil | nil,
            max_results: integer() | nil | nil,
            metadata: map(),
            next_page_token: binary() | nil | nil,
            start_at: integer() | nil | nil,
            total: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.Project do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct avatar_urls: :optional,
            category: :optional,
            description: :optional,
            id: :optional,
            key: :required,
            lead: :optional,
            metadata: :optional,
            name: :optional,
            project_type: :optional,
            style: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Jira.Project{
            avatar_urls: map() | nil | nil,
            category: map() | nil | nil,
            description: binary() | nil | nil,
            id: binary() | nil | nil,
            key: binary(),
            lead:
              %Jido.Connect.Jira.User{
                account_id: binary(),
                account_type: binary() | nil | nil,
                active: boolean() | nil | nil,
                avatar_urls: map() | nil | nil,
                display_name: binary() | nil | nil,
                email: binary() | nil | nil,
                locale: binary() | nil | nil,
                metadata: map(),
                time_zone: binary() | nil | nil
              }
              | nil
              | nil,
            metadata: map(),
            name: binary() | nil | nil,
            project_type: binary() | nil | nil,
            style: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.ScopeResolver do
    @spec required_scopes(map(), term(), term()) :: [String.t()]
  end

  public_api Jido.Connect.Jira.Status do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct category: :optional,
            description: :optional,
            icon_url: :optional,
            id: :required,
            metadata: :optional,
            name: :optional
    @type t() :: %Jido.Connect.Jira.Status{
            category: map() | nil | nil,
            description: binary() | nil | nil,
            icon_url: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.Transition do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct fields: :optional,
            has_screen: :optional,
            id: :required,
            is_conditional: :optional,
            is_global: :optional,
            is_initial: :optional,
            metadata: :optional,
            name: :optional,
            to_status: :optional
    @type t() :: %Jido.Connect.Jira.Transition{
            fields: map() | nil | nil,
            has_screen: boolean() | nil | nil,
            id: binary(),
            is_conditional: boolean() | nil | nil,
            is_global: boolean() | nil | nil,
            is_initial: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            to_status:
              %Jido.Connect.Jira.Status{
                category: map() | nil | nil,
                description: binary() | nil | nil,
                icon_url: binary() | nil | nil,
                id: binary(),
                metadata: map(),
                name: binary() | nil | nil
              }
              | nil
              | nil
          }
  end

  public_api Jido.Connect.Jira.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct account_id: :required,
            account_type: :optional,
            active: :optional,
            avatar_urls: :optional,
            display_name: :optional,
            email: :optional,
            locale: :optional,
            metadata: :optional,
            time_zone: :optional
    @type t() :: %Jido.Connect.Jira.User{
            account_id: binary(),
            account_type: binary() | nil | nil,
            active: boolean() | nil | nil,
            avatar_urls: map() | nil | nil,
            display_name: binary() | nil | nil,
            email: binary() | nil | nil,
            locale: binary() | nil | nil,
            metadata: map(),
            time_zone: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Jira.Webhook.Changelog do
    @spec normalize(map(), String.t()) :: Jido.Connect.Jira.Webhook.Payload.result(map() | nil)
  end

  public_api Jido.Connect.Jira.Webhook.CommentSignal do
    @spec change_type(String.t()) :: String.t()
    @spec normalize(String.t(), map()) :: Jido.Connect.Jira.Webhook.Payload.result(map())
  end

  public_api Jido.Connect.Jira.Webhook.IssueSignal do
    @spec change_type(String.t()) :: String.t()
    @spec normalize(String.t(), map()) :: Jido.Connect.Jira.Webhook.Payload.result(map())
  end

  public_api Jido.Connect.Jira.Webhook.Payload do
    @spec dig(term(), [String.t()]) :: term()
    @spec epoch_to_iso8601(term()) :: :error | {:ok, String.t()}
    @spec id(map(), String.t(), String.t()) :: result(String.t())
    @spec invalid(String.t(), String.t()) :: Jido.Connect.Error.ProviderError.t()
    @spec matched_webhook_ids(map(), String.t()) :: result([String.t()] | nil)
    @spec object(map(), String.t(), String.t(), String.t()) :: result(map() | nil)
    @spec required_object(map(), String.t(), String.t(), String.t()) :: result(map())
    @spec timestamp(map(), String.t()) :: result(String.t() | nil)
    @type result(value) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, value}
  end

  public_api Jido.Connect.Jira.Webhook.Verification do
    @function verify_delivery: 3
    @spec parse_headers(map()) :: %{
            delivery_id: String.t() | nil,
            flow: String.t() | nil,
            signature: String.t() | nil
          }
    @spec verify_delivery(binary(), map(), String.t() | nil, keyword()) ::
            {:error, Jido.Connect.Error.AuthError.t() | Jido.Connect.Error.ProviderError.t()}
            | {:ok, Jido.Connect.WebhookDelivery.t()}
    @spec verify_signature(term(), term(), String.t() | nil) ::
            :ok | {:error, Jido.Connect.Error.AuthError.t()}
  end

  public_api Jido.Connect.Jira.Webhook do
    @function verify_delivery: 3
    @function verify_delivery: 4
    @spec comment_change_type(String.t()) :: String.t()
    @spec compute_signature(raw_body :: String.t(), shared_secret :: String.t()) :: String.t()
    @spec issue_change_type(String.t()) :: String.t()
    @spec issue_key(map()) :: String.t() | nil
    @spec normalize_event(term()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec supported_events() :: [String.t()]
    @spec timestamp_to_iso8601(term()) :: String.t() | nil
    @spec to_public_map(Jido.Connect.WebhookDelivery.t()) :: map()
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Jira do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
