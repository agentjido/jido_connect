defmodule JidoConnectSalesforce.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Salesforce.Account do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct account_id: :required,
            annual_revenue: :optional,
            attributes: :optional,
            billing_city: :optional,
            billing_country: :optional,
            billing_state: :optional,
            created_at: :optional,
            description: :optional,
            industry: :optional,
            metadata: :optional,
            name: :optional,
            number_of_employees: :optional,
            owner_id: :optional,
            phone: :optional,
            properties: :optional,
            type: :optional,
            updated_at: :optional,
            website: :optional
    @type t() :: %Jido.Connect.Salesforce.Account{
            account_id: binary(),
            annual_revenue: integer() | nil | nil,
            attributes: map() | nil | nil,
            billing_city: binary() | nil | nil,
            billing_country: binary() | nil | nil,
            billing_state: binary() | nil | nil,
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            industry: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            number_of_employees: integer() | nil | nil,
            owner_id: binary() | nil | nil,
            phone: binary() | nil | nil,
            properties: map(),
            type: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            website: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Salesforce.Client.Contacts do
    @function create_contact: 2
    @function get_contact: 2
    @function list_contacts: 2
    @function update_contact: 2
  end

  public_api Jido.Connect.Salesforce.Client.Leads do
    @function create_lead: 2
    @function update_lead: 2
  end

  public_api Jido.Connect.Salesforce.Client.Objects do
    @function create_record: 2
    @function describe_object: 2
    @function get_record: 2
    @function list_recent: 2
    @function query: 2
    @function query_more: 2
    @function update_record: 2
  end

  public_api Jido.Connect.Salesforce.Client.Params do
    @function contact_write_body: 1
    @function contacts_soql: 0
    @function contacts_soql: 1
    @function default_contact_fields: 0
    @function lead_write_body: 1
    @function record_write_body: 1
    @function task_write_body: 1
  end

  public_api Jido.Connect.Salesforce.Client.Response do
    @function handle_get_response: 2
    @function handle_list_response: 2
  end

  public_api Jido.Connect.Salesforce.Client.Tasks do
    @function create_task: 2
    @function update_task: 2
  end

  public_api Jido.Connect.Salesforce.Client.Transport do
    @function api_request: 2
    @function handle_error_response: 1
    @spec api_request(String.t(), String.t(), keyword()) :: Req.Request.t()
    @spec api_version() :: String.t()
    @spec default_instance_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec rest_base(String.t()) :: String.t()
  end

  public_api Jido.Connect.Salesforce.Client do
    @function create_contact: 2
    @function create_lead: 2
    @function create_record: 2
    @function create_task: 2
    @function credential_token: 1
    @function describe_object: 2
    @function get_contact: 2
    @function get_record: 2
    @function instance_url: 1
    @function list_contacts: 2
    @function list_recent: 2
    @function query: 2
    @function query_more: 2
    @function resolve: 1
    @function update_contact: 2
    @function update_lead: 2
    @function update_record: 2
    @function update_task: 2
  end

  public_api Jido.Connect.Salesforce.Contact do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct account_id: :optional,
            attributes: :optional,
            contact_id: :required,
            created_at: :optional,
            email: :optional,
            first_name: :optional,
            last_name: :optional,
            mailing_address: :optional,
            metadata: :optional,
            owner_id: :optional,
            phone: :optional,
            properties: :optional,
            title: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Salesforce.Contact{
            account_id: binary() | nil | nil,
            attributes: map() | nil | nil,
            contact_id: binary(),
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            first_name: binary() | nil | nil,
            last_name: binary() | nil | nil,
            mailing_address: map() | nil | nil,
            metadata: map(),
            owner_id: binary() | nil | nil,
            phone: binary() | nil | nil,
            properties: map(),
            title: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.DescribeMetadata do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct createable: :optional,
            deletable: :optional,
            fields: :optional,
            key_prefix: :optional,
            label: :optional,
            label_plural: :optional,
            metadata: :optional,
            name: :required,
            queryable: :optional,
            searchable: :optional,
            updateable: :optional
    @type t() :: %Jido.Connect.Salesforce.DescribeMetadata{
            createable: boolean(),
            deletable: boolean(),
            fields: [map()],
            key_prefix: binary() | nil | nil,
            label: binary() | nil | nil,
            label_plural: binary() | nil | nil,
            metadata: map(),
            name: binary(),
            queryable: boolean(),
            searchable: boolean(),
            updateable: boolean()
          }
  end

  public_api Jido.Connect.Salesforce.Lead do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attributes: :optional,
            company: :optional,
            converted_account_id: :optional,
            converted_contact_id: :optional,
            created_at: :optional,
            email: :optional,
            first_name: :optional,
            last_name: :optional,
            lead_id: :required,
            metadata: :optional,
            owner_id: :optional,
            phone: :optional,
            properties: :optional,
            source: :optional,
            status: :optional,
            title: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Salesforce.Lead{
            attributes: map() | nil | nil,
            company: binary() | nil | nil,
            converted_account_id: binary() | nil | nil,
            converted_contact_id: binary() | nil | nil,
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            first_name: binary() | nil | nil,
            last_name: binary() | nil | nil,
            lead_id: binary(),
            metadata: map(),
            owner_id: binary() | nil | nil,
            phone: binary() | nil | nil,
            properties: map(),
            source: binary() | nil | nil,
            status: binary() | nil | nil,
            title: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.Normalizer do
    @function query_result: 1
    @spec account(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Account.t()}
    @spec contact(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Contact.t()}
    @spec describe_metadata(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Salesforce.DescribeMetadata.t()}
    @spec lead(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Lead.t()}
    @spec opportunity(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Opportunity.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Pagination.t()}
    @spec query_result(map(), (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, Jido.Connect.Salesforce.QueryResult.t()}
    @spec sobject_record(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Salesforce.SObjectRecord.t()}
    @spec task(map()) :: {:error, term()} | {:ok, Jido.Connect.Salesforce.Task.t()}
  end

  public_api Jido.Connect.Salesforce.Opportunity do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct account_id: :optional,
            amount: :optional,
            attributes: :optional,
            close_date: :optional,
            created_at: :optional,
            currency: :optional,
            description: :optional,
            metadata: :optional,
            name: :optional,
            opportunity_id: :required,
            owner_id: :optional,
            probability: :optional,
            properties: :optional,
            stage: :optional,
            type: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.Salesforce.Opportunity{
            account_id: binary() | nil | nil,
            amount: integer() | nil | nil,
            attributes: map() | nil | nil,
            close_date: binary() | nil | nil,
            created_at: binary() | nil | nil,
            currency: binary() | nil | nil,
            description: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            opportunity_id: binary(),
            owner_id: binary() | nil | nil,
            probability: integer() | nil | nil,
            properties: map(),
            stage: binary() | nil | nil,
            type: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct done: :optional,
            metadata: :optional,
            next_records_url: :optional,
            total_size: :optional
    @type t() :: %Jido.Connect.Salesforce.Pagination{
            done: boolean(),
            metadata: map(),
            next_records_url: binary() | nil | nil,
            total_size: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.QueryResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct done: :optional,
            metadata: :optional,
            next_records_url: :optional,
            records: :optional,
            total_size: :optional
    @type t() :: %Jido.Connect.Salesforce.QueryResult{
            done: boolean(),
            metadata: map(),
            next_records_url: binary() | nil | nil,
            records: [any()],
            total_size: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.SObjectRecord do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attributes: :optional,
            fields: :optional,
            id: :required,
            metadata: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Salesforce.SObjectRecord{
            attributes: map() | nil | nil,
            fields: map(),
            id: binary(),
            metadata: map(),
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Salesforce.Task do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct activity_date: :optional,
            attributes: :optional,
            created_at: :optional,
            description: :optional,
            metadata: :optional,
            owner_id: :optional,
            priority: :optional,
            properties: :optional,
            status: :optional,
            subject: :optional,
            task_id: :required,
            updated_at: :optional,
            what_id: :optional,
            who_id: :optional
    @type t() :: %Jido.Connect.Salesforce.Task{
            activity_date: binary() | nil | nil,
            attributes: map() | nil | nil,
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            metadata: map(),
            owner_id: binary() | nil | nil,
            priority: binary() | nil | nil,
            properties: map(),
            status: binary() | nil | nil,
            subject: binary() | nil | nil,
            task_id: binary(),
            updated_at: binary() | nil | nil,
            what_id: binary() | nil | nil,
            who_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Salesforce do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
