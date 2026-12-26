defmodule JidoConnectPosthog.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.PostHog.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec writer() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.PostHog.Client.Normalizer do
    @spec event(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.Event.t()}
    @spec feature_flag(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.FeatureFlag.t()}
    @spec flag_evaluation(map()) ::
            {:error, term()} | {:ok, Jido.Connect.PostHog.FlagEvaluation.t()}
    @spec insight(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.Insight.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.Pagination.t()}
    @spec person(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.Person.t()}
    @spec query_result(map()) :: {:error, term()} | {:ok, Jido.Connect.PostHog.QueryResult.t()}
  end

  public_api Jido.Connect.PostHog.Client.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.PostHog.Client do
    @function batch_capture_events: 2
    @function capture_event: 3
    @function decide_feature_flag: 3
    @function get_event: 2
    @function get_feature_flag: 2
    @function get_insight: 2
    @function get_person: 2
    @function list_events: 1
    @function list_feature_flags: 1
    @function list_insights: 1
    @function list_persons: 1
    @function run_query: 2
    @spec batch_capture_events(String.t(), [map()], keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec capture_event(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec credential_token(map()) :: String.t() | nil
    @spec decide_feature_flag(String.t(), String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec get_event(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec get_feature_flag(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec get_insight(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec get_person(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
    @spec list_events(String.t(), keyword()) :: {:error, term()} | {:ok, Req.Response.t()}
    @spec list_feature_flags(String.t(), keyword()) :: {:error, term()} | {:ok, Req.Response.t()}
    @spec list_insights(String.t(), keyword()) :: {:error, term()} | {:ok, Req.Response.t()}
    @spec list_persons(String.t(), keyword()) :: {:error, term()} | {:ok, Req.Response.t()}
    @spec resolve(map()) :: module()
    @spec run_query(String.t(), String.t(), keyword()) ::
            {:error, term()} | {:ok, Req.Response.t()}
  end

  public_api Jido.Connect.PostHog.Event do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct distinct_id: :optional,
            event: :optional,
            id: :required,
            metadata: :optional,
            properties: :optional,
            timestamp: :optional
    @type t() :: %Jido.Connect.PostHog.Event{
            distinct_id: binary() | nil | nil,
            event: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            properties: map(),
            timestamp: binary() | nil | nil
          }
  end

  public_api Jido.Connect.PostHog.FeatureFlag do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active: :optional,
            created_at: :optional,
            description: :optional,
            filters: :optional,
            id: :required,
            key: :optional,
            metadata: :optional,
            name: :optional,
            rollout_percentage: :optional
    @type t() :: %Jido.Connect.PostHog.FeatureFlag{
            active: boolean() | nil | nil,
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            filters: map() | nil | nil,
            id: binary(),
            key: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            rollout_percentage: nil | nil | number()
          }
  end

  public_api Jido.Connect.PostHog.FlagEvaluation do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct enabled: :optional,
            flag_key: :required,
            metadata: :optional,
            payload: :optional,
            reason: :optional,
            variant: :optional
    @type t() :: %Jido.Connect.PostHog.FlagEvaluation{
            enabled: boolean() | nil | nil,
            flag_key: binary(),
            metadata: map(),
            payload: map() | nil | nil,
            reason: binary() | nil | nil,
            variant: binary() | nil | nil
          }
  end

  public_api Jido.Connect.PostHog.Insight do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            derived_name: :optional,
            description: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            result: :optional,
            short_id: :optional,
            type: :optional,
            updated_at: :optional
    @type t() :: %Jido.Connect.PostHog.Insight{
            created_at: binary() | nil | nil,
            derived_name: binary() | nil | nil,
            description: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            result: [map()] | nil | nil,
            short_id: binary() | nil | nil,
            type: binary() | nil | nil,
            updated_at: binary() | nil | nil
          }
  end

  public_api Jido.Connect.PostHog.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct count: :optional, metadata: :optional, next: :optional, previous: :optional
    @type t() :: %Jido.Connect.PostHog.Pagination{
            count: integer() | nil | nil,
            metadata: map(),
            next: binary() | nil | nil,
            previous: binary() | nil | nil
          }
  end

  public_api Jido.Connect.PostHog.Person do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            distinct_ids: :optional,
            email: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            properties: :optional
    @type t() :: %Jido.Connect.PostHog.Person{
            created_at: binary() | nil | nil,
            distinct_ids: [binary()],
            email: binary() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            properties: map()
          }
  end

  public_api Jido.Connect.PostHog.QueryResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct columns: :optional,
            has_more: :optional,
            metadata: :optional,
            query: :optional,
            results: :optional
    @type t() :: %Jido.Connect.PostHog.QueryResult{
            columns: [binary()],
            has_more: boolean() | nil | nil,
            metadata: map(),
            query: binary() | nil | nil,
            results: [map()]
          }
  end

  public_api Jido.Connect.PostHog.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.PostHog do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
