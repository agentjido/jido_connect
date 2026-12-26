defmodule JidoConnectMicrosoft.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Microsoft.Account do
    @function from_graph_user!: 1
    @function from_graph_user: 1
    @spec from_graph_user!(map(), map()) :: t()
    @spec from_graph_user(map(), map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec to_subject(t()) :: map()
    @struct avatar_url: :optional,
            display_name: :optional,
            email: :optional,
            id: :optional,
            locale: :optional,
            metadata: :optional,
            tenant_id: :optional
    @type t() :: %Jido.Connect.Microsoft.Account{
            avatar_url: binary() | nil | nil,
            display_name: binary() | nil | nil,
            email: binary() | nil | nil,
            id: binary() | nil | nil,
            locale: binary() | nil | nil,
            metadata: map(),
            tenant_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Microsoft.AuthProfile do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct credential_fields: :optional,
            default?: :optional,
            default_scopes: :optional,
            id: :required,
            implemented?: :optional,
            kind: :required,
            label: :required,
            lease_fields: :optional,
            metadata: :optional,
            optional_scopes: :optional,
            owner: :required,
            refresh_token_field: :optional,
            scopes: :optional,
            setup: :required,
            subject: :required,
            token_field: :optional
    @type t() :: %Jido.Connect.Microsoft.AuthProfile{
            credential_fields: [atom()],
            default?: boolean(),
            default_scopes: [binary()],
            id: atom(),
            implemented?: boolean(),
            kind: :oauth2,
            label: binary(),
            lease_fields: [atom()],
            metadata: map(),
            optional_scopes: [binary()],
            owner: :app_user | :org | :system | :tenant | :user,
            refresh_token_field: atom() | nil | nil,
            scopes: [binary()],
            setup: atom(),
            subject: atom(),
            token_field: atom()
          }
  end

  public_api Jido.Connect.Microsoft.AuthProfiles do
    @spec all() :: [Jido.Connect.Microsoft.AuthProfile.t()]
    @spec fetch!(atom()) :: Jido.Connect.Microsoft.AuthProfile.t()
    @spec fetch(atom()) :: :error | {:ok, Jido.Connect.Microsoft.AuthProfile.t()}
    @spec ids() :: [:application | :user]
  end

  public_api Jido.Connect.Microsoft.Availability do
    @spec all() :: [t()]
    @spec available?(atom()) :: boolean()
    @spec catalog() :: %{required(atom()) => t()}
    @spec fetch!(atom()) :: t()
    @spec fetch(atom()) :: :error | {:ok, t()}
    @spec ids() :: [atom()]
    @spec read_only_scopes(atom()) :: [String.t()]
    @struct description: :required,
            foundation_contracts: :required,
            id: :required,
            label: :required,
            metadata: :optional,
            product_package: :optional,
            scopes: :required,
            status: :required
    @type status() :: :available | :planned
    @type t() :: %Jido.Connect.Microsoft.Availability{
            description: String.t(),
            foundation_contracts: [atom()],
            id: atom(),
            label: String.t(),
            metadata: map(),
            product_package: atom() | nil,
            scopes: [String.t()],
            status: status()
          }
  end

  public_api Jido.Connect.Microsoft.Checkpoint do
    @function expired: 3
    @function invalid_response: 1
    @spec expired(String.t(), term(), Jido.Connect.Error.ProviderError.t(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec expired_provider_error?(Jido.Connect.Error.ProviderError.t()) :: boolean()
    @spec invalid_response(String.t(), map()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec reset_guidance() :: map()
  end

  public_api Jido.Connect.Microsoft.Connections do
    @function application_connection: 1
    @function user_connection: 1
    @spec application_connection(keyword() | map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Connection.t()}
    @spec user_connection(keyword() | map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Connection.t()}
  end

  public_api Jido.Connect.Microsoft.OAuth do
    @function client_credentials: 0
    @function credential_lease: 2
    @function exchange_code: 1
    @function refresh_token: 1
    @spec authorize_url(keyword()) :: String.t()
    @spec client_credentials(keyword()) :: {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec credential_lease(Jido.Connect.Connection.t(), map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.CredentialLease.t()}
    @spec exchange_code(String.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec refresh_token(String.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Microsoft.Pagination do
    @function checkpoint: 1
    @function query: 0
    @function query: 1
    @spec checkpoint(map(), map()) :: map()
    @spec delta_link(map()) :: String.t() | nil
    @spec has_more?(map()) :: boolean()
    @spec next_link(map()) :: String.t() | nil
    @spec query(map(), keyword() | map()) :: map()
    @spec values(map()) :: [map()]
  end

  public_api Jido.Connect.Microsoft.Scopes do
    @function encode: 1
    @spec catalog() :: map()
    @spec encode(String.t() | [String.t()], keyword()) :: String.t()
    @spec include?([String.t()], [String.t()]) :: boolean()
    @spec missing([String.t()], [String.t()]) :: [String.t()]
    @spec normalize(String.t() | [String.t() | atom()] | nil) :: [String.t()]
    @spec product(atom()) :: [String.t()]
    @spec user_default() :: [String.t()]
    @spec user_optional() :: [String.t()]
  end

  public_api Jido.Connect.Microsoft.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec rate_limited?(term() | {:ok, map()}) :: boolean()
    @spec request(Req.Request.t(), Jido.Connect.Provider.Transport.method(), keyword()) :: term()
    @spec request(String.t(), keyword()) :: Req.Request.t()
    @spec response_metadata({:error, term()} | {:ok, map()}) :: map()
    @spec retryable?(term()) :: boolean()
  end

  public_api Jido.Connect.Microsoft do
    @spec auth_profiles() :: [atom()]
    @spec availability() :: [atom()]
    @spec provider() :: :microsoft
  end
end
