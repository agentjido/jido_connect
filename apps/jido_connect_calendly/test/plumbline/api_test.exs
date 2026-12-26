defmodule JidoConnectCalendly.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Calendly.Cancellation do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct canceled_at: :optional,
            canceled_by: :optional,
            event_uri: :optional,
            invitee_uri: :optional,
            metadata: :optional,
            organization_uri: :optional,
            reason: :optional
    @type t() :: %Jido.Connect.Calendly.Cancellation{
            canceled_at: binary() | nil | nil,
            canceled_by: binary() | nil | nil,
            event_uri: binary() | nil | nil,
            invitee_uri: binary() | nil | nil,
            metadata: map(),
            organization_uri: binary() | nil | nil,
            reason: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Calendly.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec full() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec webhook() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Calendly.Client.EventTypes do
    @spec get_event_type(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_event_types(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Client.Invitees do
    @spec cancel_invitee(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_invitee(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_invitees(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Client.Response do
    @spec handle_delete_response(term(), String.t() | atom()) :: {:error, term()} | {:ok, map()}
    @spec handle_entity_response(term(), (map() -> term()), String.t() | atom()) ::
            {:error, term()} | {:ok, map()}
    @spec handle_list_response(term(), (map() -> term()), String.t() | atom()) ::
            {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Client.ScheduledEvents do
    @spec get_scheduled_event(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_scheduled_events(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Client.Transport do
    @function api_request: 1
    @function handle_error_response: 1
    @spec api_request(String.t(), keyword()) :: Req.Request.t()
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Calendly.Client.WebhookSubscriptions do
    @spec create_webhook(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_webhook(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_webhooks(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Client do
    @function cancel_invitee: 2
    @function create_webhook: 2
    @function delete_webhook: 2
    @function get_event_type: 2
    @function get_invitee: 2
    @function get_scheduled_event: 2
    @function list_event_types: 2
    @function list_invitees: 2
    @function list_scheduled_events: 2
    @function list_webhooks: 2
    @spec credential_token(map()) :: String.t() | nil
    @spec resolve(map()) :: module()
  end

  public_api Jido.Connect.Calendly.EventType do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active: :optional,
            color: :optional,
            created_at: :optional,
            description: :optional,
            duration: :optional,
            kind: :optional,
            location: :optional,
            metadata: :optional,
            name: :optional,
            owner_type: :optional,
            owner_uri: :optional,
            pooling_type: :optional,
            scheduling_url: :optional,
            secret: :optional,
            slug: :optional,
            updated_at: :optional,
            uri: :required
    @type t() :: %Jido.Connect.Calendly.EventType{
            active: boolean(),
            color: binary() | nil | nil,
            created_at: binary() | nil | nil,
            description: binary() | nil | nil,
            duration: integer() | nil | nil,
            kind: binary() | nil | nil,
            location: map() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            owner_type: binary() | nil | nil,
            owner_uri: binary() | nil | nil,
            pooling_type: binary() | nil | nil,
            scheduling_url: binary() | nil | nil,
            secret: boolean(),
            slug: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary()
          }
  end

  public_api Jido.Connect.Calendly.Invitee do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct cancel_url: :optional,
            canceled_by: :optional,
            cancellation_reason: :optional,
            created_at: :optional,
            email: :optional,
            event_uri: :optional,
            metadata: :optional,
            name: :optional,
            new_invitee_uri: :optional,
            old_invitee_uri: :optional,
            questions_and_answers: :optional,
            reschedule_reason: :optional,
            reschedule_url: :optional,
            status: :optional,
            timezone: :optional,
            updated_at: :optional,
            uri: :required
    @type t() :: %Jido.Connect.Calendly.Invitee{
            cancel_url: binary() | nil | nil,
            canceled_by: binary() | nil | nil,
            cancellation_reason: binary() | nil | nil,
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            event_uri: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            new_invitee_uri: binary() | nil | nil,
            old_invitee_uri: binary() | nil | nil,
            questions_and_answers: [map()],
            reschedule_reason: binary() | nil | nil,
            reschedule_url: binary() | nil | nil,
            status: binary() | nil | nil,
            timezone: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary()
          }
  end

  public_api Jido.Connect.Calendly.Normalizer do
    @function scheduled_event: 1
    @function webhook_subscription: 1
    @spec event_type(term()) :: {:error, term()} | {:ok, map()}
    @spec event_type_list(term()) :: {:error, term()} | {:ok, map()}
    @spec invitee(term()) :: {:error, term()} | {:ok, map()}
    @spec invitee_list(term()) :: {:error, term()} | {:ok, map()}
    @spec scheduled_event_list(term()) :: {:error, term()} | {:ok, map()}
    @spec webhook_subscription_list(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calendly.Organization do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_at: :optional,
            invite_url: :optional,
            metadata: :optional,
            name: :optional,
            owner_uri: :optional,
            scheduling_url: :optional,
            slug: :optional,
            updated_at: :optional,
            uri: :required
    @type t() :: %Jido.Connect.Calendly.Organization{
            created_at: binary() | nil | nil,
            invite_url: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            owner_uri: binary() | nil | nil,
            scheduling_url: binary() | nil | nil,
            slug: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary()
          }
  end

  public_api Jido.Connect.Calendly.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct count: :optional,
            items: :optional,
            metadata: :optional,
            next_page: :optional,
            previous_page: :optional
    @type t() :: %Jido.Connect.Calendly.Pagination{
            count: integer() | nil | nil,
            items: [map()],
            metadata: map(),
            next_page: binary() | nil | nil,
            previous_page: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Calendly.ScheduledEvent do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct cancellation: :optional,
            created_at: :optional,
            end_time: :optional,
            event_type_name: :optional,
            event_type_uri: :optional,
            invitees: :optional,
            invitees_counter: :optional,
            location: :optional,
            metadata: :optional,
            name: :optional,
            organization_uri: :optional,
            start_time: :optional,
            status: :optional,
            updated_at: :optional,
            uri: :required
    @type t() :: %Jido.Connect.Calendly.ScheduledEvent{
            cancellation:
              %Jido.Connect.Calendly.Cancellation{
                canceled_at: term(),
                canceled_by: term(),
                event_uri: term(),
                invitee_uri: term(),
                metadata: term(),
                organization_uri: term(),
                reason: term()
              }
              | nil
              | nil,
            created_at: binary() | nil | nil,
            end_time: binary() | nil | nil,
            event_type_name: binary() | nil | nil,
            event_type_uri: binary() | nil | nil,
            invitees: [
              %Jido.Connect.Calendly.Invitee{
                cancel_url: binary() | nil | nil,
                canceled_by: binary() | nil | nil,
                cancellation_reason: binary() | nil | nil,
                created_at: binary() | nil | nil,
                email: binary() | nil | nil,
                event_uri: binary() | nil | nil,
                metadata: map(),
                name: binary() | nil | nil,
                new_invitee_uri: binary() | nil | nil,
                old_invitee_uri: binary() | nil | nil,
                questions_and_answers: [map()],
                reschedule_reason: binary() | nil | nil,
                reschedule_url: binary() | nil | nil,
                status: binary() | nil | nil,
                timezone: binary() | nil | nil,
                updated_at: binary() | nil | nil,
                uri: binary()
              }
            ],
            invitees_counter: map(),
            location: map() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            organization_uri: binary() | nil | nil,
            start_time: binary() | nil | nil,
            status: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary()
          }
  end

  public_api Jido.Connect.Calendly.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Calendly.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct avatar_url: :optional,
            created_at: :optional,
            email: :optional,
            metadata: :optional,
            name: :optional,
            organization_uri: :optional,
            scheduling_url: :optional,
            slug: :optional,
            timezone: :optional,
            updated_at: :optional,
            uri: :required
    @type t() :: %Jido.Connect.Calendly.User{
            avatar_url: binary() | nil | nil,
            created_at: binary() | nil | nil,
            email: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            organization_uri: binary() | nil | nil,
            scheduling_url: binary() | nil | nil,
            slug: binary() | nil | nil,
            timezone: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary()
          }
  end

  public_api Jido.Connect.Calendly.Webhook do
    @spec compute_signature(raw_body :: String.t(), signing_key :: String.t()) :: String.t()
    @spec invitee_uri(map()) :: String.t() | nil
    @spec normalize_event(map()) :: {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_events([map()]) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, [map()]}
    @spec supported_events() :: [String.t()]
    @spec verify_signature(computed :: String.t(), signature :: String.t()) ::
            :ok | {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Calendly.WebhookSubscription do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct callback_url: :optional,
            created_at: :optional,
            events: :optional,
            metadata: :optional,
            organization_uri: :optional,
            scope: :optional,
            state: :optional,
            updated_at: :optional,
            uri: :required,
            user_uri: :optional
    @type t() :: %Jido.Connect.Calendly.WebhookSubscription{
            callback_url: binary() | nil | nil,
            created_at: binary() | nil | nil,
            events: [binary()],
            metadata: map(),
            organization_uri: binary() | nil | nil,
            scope: binary() | nil | nil,
            state: binary() | nil | nil,
            updated_at: binary() | nil | nil,
            uri: binary(),
            user_uri: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Calendly do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
