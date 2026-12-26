defmodule JidoConnectIntercom.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Intercom.Admin do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct avatar: :optional,
            away_mode_enabled: :optional,
            away_mode_reassign: :optional,
            email: :optional,
            has_inbox_seat: :optional,
            id: :required,
            job_title: :optional,
            metadata: :optional,
            name: :optional,
            team_ids: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Intercom.Admin{
            avatar: map() | nil | nil,
            away_mode_enabled: boolean() | nil | nil,
            away_mode_reassign: boolean() | nil | nil,
            email: binary() | nil | nil,
            has_inbox_seat: boolean() | nil | nil,
            id: binary(),
            job_title: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            team_ids: [binary()],
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Intercom.Client.Normalizer do
    @spec admin(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Admin.t()}
    @spec company(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Company.t()}
    @spec contact(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Contact.t()}
    @spec conversation(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Conversation.t()}
    @spec conversation_part(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Intercom.ConversationPart.t()}
    @spec normalize_webhook_event(map()) :: {:error, term()} | {:ok, map()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Pagination.t()}
    @spec tag(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Tag.t()}
    @spec team(map()) :: {:error, term()} | {:ok, Jido.Connect.Intercom.Team.t()}
  end

  public_api Jido.Connect.Intercom.Client.Response do
    @spec handle_list_response(term(), String.t() | atom()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_response(term(), String.t() | atom()) :: {:error, term()} | {:ok, map()}
    @spec handle_single_response(term(), String.t() | atom(), (map() -> term())) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Intercom.Client.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Intercom.Client do
    @function add_note: 3
    @function assign_conversation: 3
    @function create_contact: 2
    @function get_contact: 2
    @function get_conversation: 2
    @function list_admins: 1
    @function list_contacts: 1
    @function list_conversations: 1
    @function list_teams: 1
    @function reply_conversation: 3
    @function search_contacts: 2
    @function search_conversations: 2
    @function tag_contact: 3
    @function untag_contact: 3
    @function update_contact: 3
    @spec add_note(String.t(), map(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec assign_conversation(String.t(), map(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec create_contact(map(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec credential_token(map()) :: String.t() | nil
    @spec get_contact(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec get_conversation(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_admins(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_contacts(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_conversations(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec list_teams(String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec reply_conversation(String.t(), map(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec resolve(map()) :: module()
    @spec search_contacts(String.t(), String.t(), keyword()) :: {:error, term()} | {:ok, map()}
    @spec search_conversations(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec tag_contact(String.t(), [String.t()], String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec untag_contact(String.t(), [String.t()], String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
    @spec update_contact(String.t(), map(), String.t(), keyword()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Intercom.Company do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct company_id: :optional,
            created_at: :optional,
            custom_attributes: :optional,
            id: :required,
            last_request_at: :optional,
            metadata: :optional,
            monthly_spend: :optional,
            name: :optional,
            plan: :optional,
            remote_created_at: :optional,
            segments: :optional,
            session_count: :optional,
            tags: :optional,
            updated_at: :optional,
            user_count: :optional,
            workspace_id: :optional
    @type t() :: %Jido.Connect.Intercom.Company{
            company_id: binary() | nil | nil,
            created_at: integer() | nil | nil,
            custom_attributes: map() | nil | nil,
            id: binary(),
            last_request_at: integer() | nil | nil,
            metadata: map(),
            monthly_spend: integer() | nil | nil,
            name: binary() | nil | nil,
            plan: map() | nil | nil,
            remote_created_at: integer() | nil | nil,
            segments: map() | nil | nil,
            session_count: integer() | nil | nil,
            tags: map() | nil | nil,
            updated_at: integer() | nil | nil,
            user_count: integer() | nil | nil,
            workspace_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.Contact do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct avatar: :optional,
            browser: :optional,
            browser_version: :optional,
            companies: :optional,
            created_at: :optional,
            custom_attributes: :optional,
            email: :optional,
            external_id: :optional,
            has_hard_bounced: :optional,
            id: :required,
            last_contacted_at: :optional,
            last_email_opened_at: :optional,
            last_replied_at: :optional,
            last_seen_at: :optional,
            location: :optional,
            marked_email_as_spam: :optional,
            metadata: :optional,
            name: :optional,
            os: :optional,
            phone: :optional,
            role: :optional,
            signed_up_at: :optional,
            tags: :optional,
            type: :optional,
            unsubscribed_from_emails: :optional,
            updated_at: :optional,
            workspace_id: :optional
    @type t() :: %Jido.Connect.Intercom.Contact{
            avatar: map() | nil | nil,
            browser: binary() | nil | nil,
            browser_version: binary() | nil | nil,
            companies: map() | nil | nil,
            created_at: integer() | nil | nil,
            custom_attributes: map() | nil | nil,
            email: binary() | nil | nil,
            external_id: binary() | nil | nil,
            has_hard_bounced: boolean() | nil | nil,
            id: binary(),
            last_contacted_at: integer() | nil | nil,
            last_email_opened_at: integer() | nil | nil,
            last_replied_at: integer() | nil | nil,
            last_seen_at: integer() | nil | nil,
            location: map() | nil | nil,
            marked_email_as_spam: boolean() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            os: binary() | nil | nil,
            phone: binary() | nil | nil,
            role: binary() | nil | nil,
            signed_up_at: integer() | nil | nil,
            tags: map() | nil | nil,
            type: binary() | nil | nil,
            unsubscribed_from_emails: boolean() | nil | nil,
            updated_at: integer() | nil | nil,
            workspace_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.Conversation do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct admin_assignee_id: :optional,
            contacts: :optional,
            conversation_parts: :optional,
            created_at: :optional,
            custom_attributes: :optional,
            id: :required,
            metadata: :optional,
            open: :optional,
            priority: :optional,
            read: :optional,
            snoozed_until: :optional,
            source: :optional,
            state: :optional,
            statistics: :optional,
            tags: :optional,
            team_assignee_id: :optional,
            teammates: :optional,
            title: :optional,
            type: :optional,
            updated_at: :optional,
            waiting_since: :optional,
            workspace_id: :optional
    @type t() :: %Jido.Connect.Intercom.Conversation{
            admin_assignee_id: binary() | nil | nil,
            contacts: map() | nil | nil,
            conversation_parts: map() | nil | nil,
            created_at: integer() | nil | nil,
            custom_attributes: map() | nil | nil,
            id: binary(),
            metadata: map(),
            open: boolean() | nil | nil,
            priority: binary() | nil | nil,
            read: boolean() | nil | nil,
            snoozed_until: integer() | nil | nil,
            source: map() | nil | nil,
            state: binary() | nil | nil,
            statistics: map() | nil | nil,
            tags: map() | nil | nil,
            team_assignee_id: binary() | nil | nil,
            teammates: map() | nil | nil,
            title: binary() | nil | nil,
            type: binary() | nil | nil,
            updated_at: integer() | nil | nil,
            waiting_since: integer() | nil | nil,
            workspace_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.ConversationPart do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct assigned_to: :optional,
            attachments: :optional,
            author: :optional,
            body: :optional,
            created_at: :optional,
            id: :required,
            metadata: :optional,
            notified_at: :optional,
            part_type: :optional,
            type: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Intercom.ConversationPart{
            assigned_to: map() | nil | nil,
            attachments: [map()],
            author: map() | nil | nil,
            body: binary() | nil | nil,
            created_at: integer() | nil | nil,
            id: binary(),
            metadata: map(),
            notified_at: integer() | nil | nil,
            part_type: binary() | nil | nil,
            type: binary() | nil | nil,
            updated_at: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional,
            next: :optional,
            page: :optional,
            per_page: :optional,
            total_count: :optional,
            total_pages: :optional
    @type t() :: %Jido.Connect.Intercom.Pagination{
            metadata: map(),
            next: map() | nil | nil,
            page: integer() | nil | nil,
            per_page: integer() | nil | nil,
            total_count: integer() | nil | nil,
            total_pages: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Intercom.Tag do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct id: :required, metadata: :optional, name: :optional, type: :optional
    @type t() :: %Jido.Connect.Intercom.Tag{
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.Team do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct admin_ids: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Intercom.Team{
            admin_ids: [binary()],
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Intercom.Webhook do
    @spec change_type(String.t()) :: String.t()
    @spec compute_signature(raw_body :: String.t(), webhook_secret :: String.t()) :: String.t()
    @spec contact_id(map()) :: String.t() | nil
    @spec contact_topics() :: [String.t()]
    @spec conversation_id(map()) :: String.t() | nil
    @spec conversation_topics() :: [String.t()]
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec supported_topics() :: [String.t()]
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Intercom do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
