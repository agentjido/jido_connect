defmodule JidoConnectGoogleSearchConsole.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.SearchConsole.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec seo() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.SearchConsole.Client.Response do
    @spec handle_search_analytics_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_site_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_site_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_sitemap_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_sitemap_submit_response(term(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec handle_url_inspection_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.SearchConsole.Client.SearchAnalytics do
    @spec query_search_analytics(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.SearchConsole.Client.Sitemaps do
    @spec list_sitemaps(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec submit_sitemap(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.SearchConsole.Client.Sites do
    @spec add_site(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_sites(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.SearchConsole.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec search_console_base_url() :: String.t()
    @spec search_console_request(String.t()) :: Req.Request.t()
    @spec webmasters_base_url() :: String.t()
    @spec webmasters_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.SearchConsole.Client.URLInspection do
    @spec inspect_url(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.SearchConsole.Client do
    @function add_site: 2
    @function inspect_url: 2
    @function list_sitemaps: 2
    @function list_sites: 2
    @function query_search_analytics: 2
    @function submit_sitemap: 2
  end

  public_api Jido.Connect.Google.SearchConsole.Normalizer do
    @spec search_report(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.SearchConsole.SearchReport.t()}
    @spec site(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.SearchConsole.Site.t()}
    @spec sitemap(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.SearchConsole.Sitemap.t()}
    @spec url_inspection(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.SearchConsole.URLInspection.t()}
  end

  public_api Jido.Connect.Google.SearchConsole.Row do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct clicks: :optional,
            ctr: :optional,
            impressions: :optional,
            keys: :optional,
            metadata: :optional,
            position: :optional
    @type t() :: %Jido.Connect.Google.SearchConsole.Row{
            clicks: integer(),
            ctr: float(),
            impressions: integer(),
            keys: [binary()],
            metadata: map(),
            position: float()
          }
  end

  public_api Jido.Connect.Google.SearchConsole.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.SearchConsole.SearchReport do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional,
            response_aggregation_type: :optional,
            rows: :optional,
            site_url: :optional
    @type t() :: %Jido.Connect.Google.SearchConsole.SearchReport{
            metadata: map(),
            response_aggregation_type: binary() | nil | nil,
            rows: [
              %Jido.Connect.Google.SearchConsole.Row{
                clicks: integer(),
                ctr: float(),
                impressions: integer(),
                keys: [binary()],
                metadata: map(),
                position: float()
              }
            ],
            site_url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.SearchConsole.Site do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional, permission_level: :optional, site_url: :required
    @type t() :: %Jido.Connect.Google.SearchConsole.Site{
            metadata: map(),
            permission_level: binary() | nil | nil,
            site_url: binary()
          }
  end

  public_api Jido.Connect.Google.SearchConsole.Sitemap do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct contents: :optional,
            error_count: :optional,
            is_pending: :optional,
            last_downloaded: :optional,
            last_submitted: :optional,
            metadata: :optional,
            path: :required,
            type: :optional,
            warnings_count: :optional
    @type t() :: %Jido.Connect.Google.SearchConsole.Sitemap{
            contents: [map()],
            error_count: integer(),
            is_pending: boolean(),
            last_downloaded: binary() | nil | nil,
            last_submitted: binary() | nil | nil,
            metadata: map(),
            path: binary(),
            type: binary() | nil | nil,
            warnings_count: integer()
          }
  end

  public_api Jido.Connect.Google.SearchConsole.URLInspection do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct amp_result: :optional,
            index_status: :optional,
            inspection_result_link: :optional,
            metadata: :optional,
            mobile_usability_result: :optional,
            rich_results: :optional
    @type t() :: %Jido.Connect.Google.SearchConsole.URLInspection{
            amp_result: map(),
            index_status: map(),
            inspection_result_link: binary() | nil | nil,
            metadata: map(),
            mobile_usability_result: map(),
            rich_results: [map()]
          }
  end

  public_api Jido.Connect.Google.SearchConsole do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
