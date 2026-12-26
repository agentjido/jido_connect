defmodule JidoConnectHubspot.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.HubSpot.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec sales_editor() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.HubSpot.Checkpoint do
    @function expired: 3
    @function invalid_response: 1
    @spec expired(String.t(), term(), Jido.Connect.Error.ProviderError.t(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_response(String.t(), map()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec reset_guidance() :: map()
  end

  public_api Jido.Connect.HubSpot.Client.Companies do
    @spec get_company(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_companies(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_companies(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.HubSpot.Client.Contacts do
    @spec create_contact(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_contact(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_contacts(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_contacts(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_contact(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.HubSpot.Client.Deals do
    @spec create_deal(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_deal(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_deals(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec search_deals(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_deal(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.HubSpot.Client.Notes do
    @spec create_note(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.HubSpot.Client.Params do
    @spec contact_write_body(map()) :: map()
    @spec deal_write_body(map()) :: map()
    @spec default_company_properties() :: [String.t()]
    @spec default_contact_properties() :: [String.t()]
    @spec default_deal_properties() :: [String.t()]
    @spec get_params(map(), keyword() | map()) :: keyword()
    @spec list_params(map(), keyword() | map()) :: keyword()
    @spec search_body(map(), keyword() | map()) :: map()
  end

  public_api Jido.Connect.HubSpot.Client.Response do
    @spec handle_get_response(term(), (map() -> term())) :: {:error, term()} | {:ok, map()}
    @spec handle_list_response(term(), (map() -> term())) :: {:error, term()} | {:ok, map()}
    @spec handle_search_response(term(), (map() -> term())) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.HubSpot.Client.Transport do
    @function api_request: 1
    @function handle_error_response: 1
    @spec api_request(String.t(), keyword()) :: Req.Request.t()
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.HubSpot.Client do
    @function create_contact: 2
    @function create_deal: 2
    @function create_note: 2
    @function get_company: 2
    @function get_contact: 2
    @function get_deal: 2
    @function list_companies: 2
    @function list_contacts: 2
    @function list_deals: 2
    @function search_companies: 2
    @function search_contacts: 2
    @function search_deals: 2
    @function update_contact: 2
    @function update_deal: 2
    @spec credential_token(map()) :: String.t() | nil
    @spec resolve(map()) :: module()
  end

  public_api Jido.Connect.HubSpot.Company do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct annual_revenue: :optional,
            archived?: :optional,
            archived_at: :optional,
            associations: :optional,
            city: :optional,
            company_id: :required,
            country: :optional,
            created_at: :optional,
            description: :optional,
            domain: :optional,
            industry: :optional,
            metadata: :optional,
            name: :optional,
            number_of_employees: :optional,
            phone: :optional,
            properties: :optional,
            state: :optional,
            type: :optional,
            updated_at: :optional,
            website: :optional
    @type t() :: %Jido.Connect.HubSpot.Company{
            annual_revenue: integer() | nil | nil,
            archived?: boolean(),
            archived_at: binary() | nil | nil,
            associations: map() | nil | nil,
            city: binary() | nil | nil,
            company_id: binary(),
            country: binary() | nil | nil,
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            domain: binary() | nil | nil,
            industry: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            number_of_employees: integer() | nil | nil,
            phone: binary() | nil | nil,
            properties: map(),
            state: binary() | nil | nil,
            type: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            website: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Contact do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived?: :optional,
            archived_at: :optional,
            associations: :optional,
            company: :optional,
            contact_id: :required,
            created_at: :optional,
            email: :optional,
            first_name: :optional,
            job_title: :optional,
            last_name: :optional,
            lifecycle_stage: :optional,
            metadata: :optional,
            phone: :optional,
            properties: :optional,
            updated_at: :optional,
            website: :optional
    @type t() :: %Jido.Connect.HubSpot.Contact{
            archived?: boolean(),
            archived_at: binary() | nil | nil,
            associations: map() | nil | nil,
            company: binary() | nil | nil,
            contact_id: binary(),
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            first_name: binary() | nil | nil,
            job_title: binary() | nil | nil,
            last_name: binary() | nil | nil,
            lifecycle_stage: binary() | nil | nil,
            metadata: map(),
            phone: binary() | nil | nil,
            properties: map(),
            updated_at: binary() | nil | nil,
            website: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Deal do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct amount: :optional,
            archived?: :optional,
            archived_at: :optional,
            associations: :optional,
            close_date: :optional,
            created_at: :optional,
            deal_currency: :optional,
            deal_id: :required,
            deal_name: :optional,
            deal_stage: :optional,
            deal_type: :optional,
            description: :optional,
            metadata: :optional,
            owner_id: :optional,
            pipeline: :optional,
            pipeline_stage: :optional,
            probability: :optional,
            properties: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.HubSpot.Deal{
            amount: integer() | nil | nil,
            archived?: boolean(),
            archived_at: binary() | nil | nil,
            associations: map() | nil | nil,
            close_date: binary() | nil | nil,
            created_at: binary() | nil | nil,
            deal_currency: binary() | nil | nil,
            deal_id: binary(),
            deal_name: binary() | nil | nil,
            deal_stage: binary() | nil | nil,
            deal_type: binary() | nil | nil,
            description: binary() | nil | nil,
            metadata: map(),
            owner_id: binary() | nil | nil,
            pipeline: binary() | nil | nil,
            pipeline_stage:
              %Jido.Connect.HubSpot.PipelineStage{
                archived?: boolean(),
                created_at: binary() | nil | nil,
                display_order: integer() | nil | nil,
                label: binary() | nil | nil,
                metadata: map(),
                probability: integer() | nil | nil,
                stage_id: binary(),
                updated_at: binary() | nil | nil
              }
              | nil
              | nil,
            probability: integer() | nil | nil,
            properties: map(),
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Normalizer do
    @function deal: 1
    @spec company(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Company.t()}
    @spec contact(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Contact.t()}
    @spec deal(map(), keyword()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Deal.t()}
    @spec note(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Note.t()}
    @spec owner(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Owner.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Pagination.t()}
    @spec pipeline(map()) :: {:error, term()} | {:ok, Jido.Connect.HubSpot.Pipeline.t()}
    @spec pipeline_stage(map()) ::
            {:error, term()} | {:ok, Jido.Connect.HubSpot.PipelineStage.t()}
  end

  public_api Jido.Connect.HubSpot.Note do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived?: :optional,
            associations: :optional,
            body: :optional,
            company_ids: :optional,
            contact_ids: :optional,
            created_at: :optional,
            deal_ids: :optional,
            engagement_type: :optional,
            metadata: :optional,
            note_id: :required,
            owner_id: :optional,
            properties: :optional,
            ticket_ids: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.HubSpot.Note{
            archived?: boolean(),
            associations: map() | nil | nil,
            body: binary() | nil | nil,
            company_ids: [binary()],
            contact_ids: [binary()],
            created_at: binary() | nil | nil,
            deal_ids: [binary()],
            engagement_type: binary() | nil | nil,
            metadata: map(),
            note_id: binary(),
            owner_id: binary() | nil | nil,
            properties: map(),
            ticket_ids: [binary()],
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Owner do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived?: :optional,
            created_at: :optional,
            email: :optional,
            first_name: :optional,
            last_name: :optional,
            metadata: :optional,
            owner_id: :required,
            team_id: :optional,
            updated_at: :optional,
            user_id: :optional
    @type t() :: %Jido.Connect.HubSpot.Owner{
            archived?: boolean(),
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            first_name: binary() | nil | nil,
            last_name: binary() | nil | nil,
            metadata: map(),
            owner_id: binary(),
            team_id: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            user_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct after: :optional,
            before: :optional,
            link: :optional,
            metadata: :optional,
            page_size: :optional,
            total: :optional,
            total_page: :optional
    @type t() :: %Jido.Connect.HubSpot.Pagination{
            after: binary() | nil | nil,
            before: binary() | nil | nil,
            link: binary() | nil | nil,
            metadata: map(),
            page_size: integer() | nil | nil,
            total: integer() | nil | nil,
            total_page: integer() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.Pipeline do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived?: :optional,
            created_at: :optional,
            display_order: :optional,
            label: :optional,
            metadata: :optional,
            pipeline_id: :required,
            stages: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.HubSpot.Pipeline{
            archived?: boolean(),
            created_at: binary() | nil | nil,
            display_order: integer() | nil | nil,
            label: binary() | nil | nil,
            metadata: map(),
            pipeline_id: binary(),
            stages: [
              %Jido.Connect.HubSpot.PipelineStage{
                archived?: boolean(),
                created_at: binary() | nil | nil,
                display_order: integer() | nil | nil,
                label: binary() | nil | nil,
                metadata: map(),
                probability: integer() | nil | nil,
                stage_id: binary(),
                updated_at: binary() | nil | nil
              }
            ],
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.PipelineStage do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived?: :optional,
            created_at: :optional,
            display_order: :optional,
            label: :optional,
            metadata: :optional,
            probability: :optional,
            stage_id: :required,
            updated_at: :optional
    @type t() :: %Jido.Connect.HubSpot.PipelineStage{
            archived?: boolean(),
            created_at: binary() | nil | nil,
            display_order: integer() | nil | nil,
            label: binary() | nil | nil,
            metadata: map(),
            probability: integer() | nil | nil,
            stage_id: binary(),
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.HubSpot.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.HubSpot.Webhook do
    @spec compute_signature(raw_body :: String.t(), client_secret :: String.t()) :: String.t()
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec object_type(map()) :: String.t() | nil
    @spec occurred_at(map()) :: String.t() | nil
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.HubSpot do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
