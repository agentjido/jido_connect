defmodule JidoConnectGoogle.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Account do
    @function from_userinfo!: 1
    @function from_userinfo: 1
    @spec from_userinfo!(map(), map()) :: t()
    @spec from_userinfo(map(), map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec to_subject(t()) :: map()
    @struct avatar_url: :optional,
            display_name: :optional,
            email: :optional,
            hosted_domain: :optional,
            id: :optional,
            locale: :optional,
            metadata: :optional,
            verified_email?: :optional
    @type t() :: %Jido.Connect.Google.Account{
            avatar_url: binary() | nil | nil,
            display_name: binary() | nil | nil,
            email: binary() | nil | nil,
            hosted_domain: binary() | nil | nil,
            id: binary() | nil | nil,
            locale: binary() | nil | nil,
            metadata: map(),
            verified_email?: boolean()
          }
  end

  public_api Jido.Connect.Google.AuthProfile do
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
    @type t() :: %Jido.Connect.Google.AuthProfile{
            credential_fields: [atom()],
            default?: boolean(),
            default_scopes: [binary()],
            id: atom(),
            implemented?: boolean(),
            kind: :domain_delegated_service_account | :oauth2 | :service_account,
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

  public_api Jido.Connect.Google.AuthProfiles do
    @spec all() :: [Jido.Connect.Google.AuthProfile.t()]
    @spec fetch!(atom()) :: Jido.Connect.Google.AuthProfile.t()
    @spec fetch(atom()) :: :error | {:ok, Jido.Connect.Google.AuthProfile.t()}
    @spec ids() :: [:domain_delegated_service_account | :service_account | :user]
  end

  public_api Jido.Connect.Google.Checkpoint do
    @function expired: 3
    @function invalid_response: 1
    @spec expired(String.t(), term(), Jido.Connect.Error.ProviderError.t(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec expired_provider_error?(Jido.Connect.Error.ProviderError.t()) :: boolean()
    @spec invalid_response(String.t(), map()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec reset_guidance() :: map()
  end

  public_api Jido.Connect.Google.Connections do
    @function user_connection: 1
    @spec domain_delegated_service_account_connection(map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Connection.t()}
    @spec service_account_connection(map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Connection.t()}
    @spec user_connection(keyword() | map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.Connection.t()}
  end

  public_api Jido.Connect.Google.OAuth do
    @function credential_lease: 2
    @function exchange_code: 1
    @function refresh_token: 1
    @spec authorize_url(keyword()) :: String.t()
    @spec credential_lease(Jido.Connect.Connection.t(), map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.CredentialLease.t()}
    @spec exchange_code(String.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec refresh_token(String.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Pagination do
    @function checkpoint: 1
    @function query: 0
    @function query: 1
    @spec checkpoint(map(), map()) :: map()
    @spec next_page_token(map()) :: String.t() | nil
    @spec query(map(), keyword() | map()) :: map()
  end

  public_api Jido.Connect.Google.Scopes do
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

  public_api Jido.Connect.Google.ServiceAccount do
    @function assertion: 1
    @function credential_lease: 2
    @function mint_token: 1
    @spec assertion(map(), keyword()) :: {:error, Jido.Connect.Error.error()} | {:ok, String.t()}
    @spec credential_lease(Jido.Connect.Connection.t(), map(), keyword()) ::
            {:error, term()} | {:ok, Jido.Connect.CredentialLease.t()}
    @spec mint_token(map(), keyword()) :: {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Transport do
    @function handle_error_response: 1
    @function request: 1
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(Req.Request.t(), Jido.Connect.Provider.Transport.method(), keyword()) :: term()
    @spec request(String.t(), keyword()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google do
    @spec auth_profiles() :: [atom()]
    @spec provider() :: :google
  end
end
