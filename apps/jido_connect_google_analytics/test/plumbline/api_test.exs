defmodule JidoConnectGoogleAnalytics.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Analytics.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec reporter() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Analytics.Client.Metadata do
    @spec get_metadata(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Analytics.Client.PropertySummaries do
    @spec list_property_summaries(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Analytics.Client.Reports do
    @spec batch_run_reports(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec run_realtime_report(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec run_report(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Analytics.Client.Response do
    @spec handle_batch_report_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_metadata_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_property_summaries_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_realtime_report_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_report_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Analytics.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec admin_base_url() :: String.t()
    @spec admin_request(String.t()) :: Req.Request.t()
    @spec data_base_url() :: String.t()
    @spec data_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Analytics.Client do
    @function batch_run_reports: 2
    @function get_metadata: 2
    @function list_property_summaries: 2
    @function run_realtime_report: 2
    @function run_report: 2
  end

  public_api Jido.Connect.Google.Analytics.Dimension do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct category: :optional,
            custom?: :optional,
            deprecated?: :optional,
            deprecated_api_names: :optional,
            description: :optional,
            display_name: :optional,
            metadata: :optional,
            name: :required,
            value: :optional
    @type t() :: %Jido.Connect.Google.Analytics.Dimension{
            category: binary() | nil | nil,
            custom?: boolean(),
            deprecated?: boolean(),
            deprecated_api_names: [binary()],
            description: binary() | nil | nil,
            display_name: binary() | nil | nil,
            metadata: map(),
            name: binary(),
            value: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Analytics.Metric do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct blocked_reasons: :optional,
            category: :optional,
            custom?: :optional,
            deprecated?: :optional,
            deprecated_api_names: :optional,
            description: :optional,
            display_name: :optional,
            expression: :optional,
            metadata: :optional,
            name: :required,
            type: :optional,
            value: :optional
    @type t() :: %Jido.Connect.Google.Analytics.Metric{
            blocked_reasons: [binary()],
            category: binary() | nil | nil,
            custom?: boolean(),
            deprecated?: boolean(),
            deprecated_api_names: [binary()],
            description: binary() | nil | nil,
            display_name: binary() | nil | nil,
            expression: binary() | nil | nil,
            metadata: map(),
            name: binary(),
            type: binary() | nil | nil,
            value: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Analytics.Normalizer do
    @function property_summary: 1
    @spec batch_report(term()) :: {:error, term()} | {:ok, map()}
    @spec dimension(term()) :: {:error, term()} | {:ok, map()}
    @spec metadata(term()) :: {:error, term()} | {:ok, map()}
    @spec metric(term()) :: {:error, term()} | {:ok, map()}
    @spec property_summaries(term()) :: {:error, term()} | {:ok, map()}
    @spec property_summary(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec report(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Analytics.PropertySummary do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct account: :optional,
            display_name: :optional,
            metadata: :optional,
            parent: :optional,
            property: :required,
            property_type: :optional
    @type t() :: %Jido.Connect.Google.Analytics.PropertySummary{
            account: binary() | nil | nil,
            display_name: binary() | nil | nil,
            metadata: map(),
            parent: binary() | nil | nil,
            property: binary(),
            property_type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Analytics.Report do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct currency_code: :optional,
            dimension_headers: :optional,
            kind: :optional,
            maximums: :optional,
            metadata: :optional,
            metric_headers: :optional,
            minimums: :optional,
            property: :optional,
            property_quota: :optional,
            row_count: :optional,
            rows: :optional,
            time_zone: :optional,
            totals: :optional
    @type t() :: %Jido.Connect.Google.Analytics.Report{
            currency_code: binary() | nil | nil,
            dimension_headers: [
              %Jido.Connect.Google.Analytics.Dimension{
                category: binary() | nil | nil,
                custom?: boolean(),
                deprecated?: boolean(),
                deprecated_api_names: [binary()],
                description: binary() | nil | nil,
                display_name: binary() | nil | nil,
                metadata: map(),
                name: binary(),
                value: binary() | nil | nil
              }
            ],
            kind: binary() | nil | nil,
            maximums: [
              %Jido.Connect.Google.Analytics.Row{
                dimensions: [
                  %Jido.Connect.Google.Analytics.Dimension{
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    value: binary() | nil | nil
                  }
                ],
                metadata: map(),
                metrics: [
                  %Jido.Connect.Google.Analytics.Metric{
                    blocked_reasons: [binary()],
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    expression: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    type: binary() | nil | nil,
                    value: binary() | nil | nil
                  }
                ]
              }
            ],
            metadata: map(),
            metric_headers: [
              %Jido.Connect.Google.Analytics.Metric{
                blocked_reasons: [binary()],
                category: binary() | nil | nil,
                custom?: boolean(),
                deprecated?: boolean(),
                deprecated_api_names: [binary()],
                description: binary() | nil | nil,
                display_name: binary() | nil | nil,
                expression: binary() | nil | nil,
                metadata: map(),
                name: binary(),
                type: binary() | nil | nil,
                value: binary() | nil | nil
              }
            ],
            minimums: [
              %Jido.Connect.Google.Analytics.Row{
                dimensions: [
                  %Jido.Connect.Google.Analytics.Dimension{
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    value: binary() | nil | nil
                  }
                ],
                metadata: map(),
                metrics: [
                  %Jido.Connect.Google.Analytics.Metric{
                    blocked_reasons: [binary()],
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    expression: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    type: binary() | nil | nil,
                    value: binary() | nil | nil
                  }
                ]
              }
            ],
            property: binary() | nil | nil,
            property_quota: map(),
            row_count: integer(),
            rows: [
              %Jido.Connect.Google.Analytics.Row{
                dimensions: [
                  %Jido.Connect.Google.Analytics.Dimension{
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    value: binary() | nil | nil
                  }
                ],
                metadata: map(),
                metrics: [
                  %Jido.Connect.Google.Analytics.Metric{
                    blocked_reasons: [binary()],
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    expression: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    type: binary() | nil | nil,
                    value: binary() | nil | nil
                  }
                ]
              }
            ],
            time_zone: binary() | nil | nil,
            totals: [
              %Jido.Connect.Google.Analytics.Row{
                dimensions: [
                  %Jido.Connect.Google.Analytics.Dimension{
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    value: binary() | nil | nil
                  }
                ],
                metadata: map(),
                metrics: [
                  %Jido.Connect.Google.Analytics.Metric{
                    blocked_reasons: [binary()],
                    category: binary() | nil | nil,
                    custom?: boolean(),
                    deprecated?: boolean(),
                    deprecated_api_names: [binary()],
                    description: binary() | nil | nil,
                    display_name: binary() | nil | nil,
                    expression: binary() | nil | nil,
                    metadata: map(),
                    name: binary(),
                    type: binary() | nil | nil,
                    value: binary() | nil | nil
                  }
                ]
              }
            ]
          }
  end

  public_api Jido.Connect.Google.Analytics.Row do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct dimensions: :optional, metadata: :optional, metrics: :optional
    @type t() :: %Jido.Connect.Google.Analytics.Row{
            dimensions: [
              %Jido.Connect.Google.Analytics.Dimension{
                category: binary() | nil | nil,
                custom?: boolean(),
                deprecated?: boolean(),
                deprecated_api_names: [binary()],
                description: binary() | nil | nil,
                display_name: binary() | nil | nil,
                metadata: map(),
                name: binary(),
                value: binary() | nil | nil
              }
            ],
            metadata: map(),
            metrics: [
              %Jido.Connect.Google.Analytics.Metric{
                blocked_reasons: [binary()],
                category: binary() | nil | nil,
                custom?: boolean(),
                deprecated?: boolean(),
                deprecated_api_names: [binary()],
                description: binary() | nil | nil,
                display_name: binary() | nil | nil,
                expression: binary() | nil | nil,
                metadata: map(),
                name: binary(),
                type: binary() | nil | nil,
                value: binary() | nil | nil
              }
            ]
          }
  end

  public_api Jido.Connect.Google.Analytics.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Analytics do
    @function reader_pack: 0
    @function reporter_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
