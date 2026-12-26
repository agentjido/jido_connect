defmodule JidoConnectZendesk.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Zendesk.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Zendesk.Client.Normalizer do
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Comment.t()}
    @spec group(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Group.t()}
    @spec organization(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Organization.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Pagination.t()}
    @spec tag(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Tag.t()}
    @spec tag_names([String.t()]) :: [ok: Jido.Connect.Zendesk.Tag.t()]
    @spec ticket(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.Ticket.t()}
    @spec user(map()) :: {:error, term()} | {:ok, Jido.Connect.Zendesk.User.t()}
  end

  public_api Jido.Connect.Zendesk.Client.Response do
    @spec handle_comment_write_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_list_response(term(), String.t() | atom()) :: {:error, term()} | {:ok, map()}
    @spec handle_map_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_response(term(), String.t() | atom()) :: {:error, term()} | {:ok, map()}
    @spec handle_ticket_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_ticket_write_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Zendesk.Client.Transport do
    @function handle_error_response: 1
    @function request: 1
    @function token_request: 2
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t(), keyword()) :: Req.Request.t()
    @spec token_request(String.t(), String.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Zendesk.Client do
    @function add_ticket_comment: 3
    @function create_ticket: 2
    @function get_ticket: 2
    @function list_organizations: 1
    @function list_ticket_comments: 2
    @function list_tickets: 1
    @function list_users: 1
    @function search_tickets: 2
    @function update_ticket: 3
    @spec add_ticket_comment(integer(), map(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec create_ticket(map(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec credential_token(map()) :: String.t() | nil
    @spec get_ticket(integer(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_organizations(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_ticket_comments(integer(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec list_tickets(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_users(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec resolve(map()) :: module()
    @spec search_tickets(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec update_ticket(integer(), map(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Zendesk.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachments: :optional,
            author_id: :optional,
            body: :optional,
            created_at: :optional,
            html_body: :optional,
            id: :required,
            metadata: :optional,
            plain_body: :optional,
            public: :optional,
            ticket_id: :optional,
            via: :optional,
            zendesk_metadata: :optional
    @type t() :: %Jido.Connect.Zendesk.Comment{
            attachments: [map()],
            author_id: integer() | nil | nil,
            body: binary() | nil | nil,
            created_at: binary() | nil | nil,
            html_body: binary() | nil | nil,
            id: integer(),
            metadata: map(),
            plain_body: binary() | nil | nil,
            public: boolean() | nil | nil,
            ticket_id: integer() | nil | nil,
            via: map() | nil | nil,
            zendesk_metadata: map() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.Group do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            default: :optional,
            deleted: :optional,
            description: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            updated_at: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Zendesk.Group{
            created_at: binary() | nil | nil,
            default: boolean() | nil | nil,
            deleted: boolean() | nil | nil,
            description: binary() | nil | nil,
            id: integer(),
            metadata: map(),
            name: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.OAuth do
    @function authorize_url: 1
    @function exchange_code: 1
    @function exchange_code: 2
    @function refresh_token: 1
    @function refresh_token: 2
  end

  public_api Jido.Connect.Zendesk.Organization do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            details: :optional,
            domain_names: :optional,
            external_id: :optional,
            group_id: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            notes: :optional,
            shared_comments: :optional,
            shared_tickets: :optional,
            tags: :optional,
            updated_at: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Zendesk.Organization{
            created_at: binary() | nil | nil,
            details: binary() | nil | nil,
            domain_names: [binary()],
            external_id: binary() | nil | nil,
            group_id: integer() | nil | nil,
            id: integer(),
            metadata: map(),
            name: binary() | nil | nil,
            notes: binary() | nil | nil,
            shared_comments: boolean() | nil | nil,
            shared_tickets: boolean() | nil | nil,
            tags: [binary()],
            updated_at: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct after_cursor: :optional,
            before_cursor: :optional,
            count: :optional,
            has_more: :optional,
            metadata: :optional,
            next_page: :optional,
            next_url: :optional,
            prev_url: :optional,
            previous_page: :optional
    @type t() :: %Jido.Connect.Zendesk.Pagination{
            after_cursor: binary() | nil | nil,
            before_cursor: binary() | nil | nil,
            count: integer() | nil | nil,
            has_more: boolean() | nil | nil,
            metadata: map(),
            next_page: binary() | nil | nil,
            next_url: binary() | nil | nil,
            prev_url: binary() | nil | nil,
            previous_page: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Zendesk.Tag do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct count: :optional, metadata: :optional, name: :required
    @type t() :: %Jido.Connect.Zendesk.Tag{
            count: integer() | nil | nil,
            metadata: map(),
            name: binary()
          }
  end

  public_api Jido.Connect.Zendesk.Ticket do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct assignee_id: :optional,
            brand_id: :optional,
            created_at: :optional,
            custom_fields: :optional,
            description: :optional,
            due_at: :optional,
            external_id: :optional,
            form_id: :optional,
            group_id: :optional,
            id: :required,
            metadata: :optional,
            organization_id: :optional,
            priority: :optional,
            requester_id: :optional,
            satisfaction_rating: :optional,
            status: :optional,
            subject: :optional,
            tags: :optional,
            type: :optional,
            updated_at: :optional,
            url: :optional,
            via: :optional
    @type t() :: %Jido.Connect.Zendesk.Ticket{
            assignee_id: integer() | nil | nil,
            brand_id: integer() | nil | nil,
            created_at: binary() | nil | nil,
            custom_fields: [map()],
            description: binary() | nil | nil,
            due_at: binary() | nil | nil,
            external_id: binary() | nil | nil,
            form_id: integer() | nil | nil,
            group_id: integer() | nil | nil,
            id: integer(),
            metadata: map(),
            organization_id: integer() | nil | nil,
            priority: binary() | nil | nil,
            requester_id: integer() | nil | nil,
            satisfaction_rating: map() | nil | nil,
            status: binary() | nil | nil,
            subject: binary() | nil | nil,
            tags: [binary()],
            type: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            url: binary() | nil | nil,
            via: map() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active: :optional,
            alias: :optional,
            created_at: :optional,
            details: :optional,
            email: :optional,
            external_id: :optional,
            id: :required,
            locale: :optional,
            metadata: :optional,
            name: :optional,
            notes: :optional,
            organization_id: :optional,
            phone: :optional,
            photo: :optional,
            role: :optional,
            tags: :optional,
            time_zone: :optional,
            updated_at: :optional,
            verified: :optional
    @type t() :: %Jido.Connect.Zendesk.User{
            active: boolean() | nil | nil,
            alias: binary() | nil | nil,
            created_at: binary() | nil | nil,
            details: binary() | nil | nil,
            email: binary() | nil | nil,
            external_id: binary() | nil | nil,
            id: integer(),
            locale: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            notes: binary() | nil | nil,
            organization_id: integer() | nil | nil,
            phone: binary() | nil | nil,
            photo: map() | nil | nil,
            role: binary() | nil | nil,
            tags: [binary()],
            time_zone: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            verified: boolean() | nil | nil
          }
  end

  public_api Jido.Connect.Zendesk.Webhook do
    @spec compute_signature(raw_body :: String.t(), shared_secret :: String.t()) :: String.t()
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec supported_events() :: [String.t()]
    @spec ticket_change_type(String.t()) :: String.t()
    @spec ticket_id(map()) :: integer() | nil
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Zendesk do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
