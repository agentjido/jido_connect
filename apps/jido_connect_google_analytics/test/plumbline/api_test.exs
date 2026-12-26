defmodule JidoConnectGoogleAnalytics.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Analytics.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec reporter() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Analytics.Client.Metadata do
    @function get_metadata: 2
  end

  public_api Jido.Connect.Google.Analytics.Client.PropertySummaries do
    @function list_property_summaries: 2
  end

  public_api Jido.Connect.Google.Analytics.Client.Reports do
    @function batch_run_reports: 2
    @function run_realtime_report: 2
    @function run_report: 2
  end

  public_api Jido.Connect.Google.Analytics.Client.Response do
    @function handle_batch_report_response: 1
    @function handle_metadata_response: 1
    @function handle_property_summaries_response: 1
    @function handle_realtime_report_response: 1
    @function handle_report_response: 1
  end

  public_api Jido.Connect.Google.Analytics.Client.Transport do
    @function admin_base_url: 0
    @function admin_request: 1
    @function data_base_url: 0
    @function data_request: 1
    @function handle_error_response: 1
    @function invalid_success_response: 2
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
    @function batch_report: 1
    @function dimension: 1
    @function metadata: 1
    @function metric: 1
    @function property_summaries: 1
    @function property_summary: 1
    @function property_summary: 2
    @function report: 1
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
    @function required_scopes: 3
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
