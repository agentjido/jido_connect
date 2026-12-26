defmodule JidoConnectCalcom.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Calcom.Booking do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct cancellation_reason: :optional,
            description: :optional,
            duration: :optional,
            end: :optional,
            event_type_id: :optional,
            id: :optional,
            location: :optional,
            metadata: :optional,
            rescheduling_reason: :optional,
            start: :optional,
            status: :optional,
            title: :optional,
            uid: :required
    @type t() :: %Jido.Connect.Calcom.Booking{
            cancellation_reason: binary() | nil | nil,
            description: binary() | nil | nil,
            duration: integer() | nil | nil,
            end: binary() | nil | nil,
            event_type_id: integer() | nil | nil,
            id: integer() | nil | nil,
            location: binary() | nil | nil,
            metadata: map(),
            rescheduling_reason: binary() | nil | nil,
            start: binary() | nil | nil,
            status: binary() | nil | nil,
            title: binary() | nil | nil,
            uid: binary()
          }
  end

  public_api Jido.Connect.Calcom.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec booking() :: Jido.Connect.Catalog.Pack.t()
    @spec full() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec webhook() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Calcom.Client.Bookings do
    @spec cancel_booking(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_booking(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_bookings(map(), String.t()) :: {:error, term()} | {:ok, [map()] | map()}
    @spec reschedule_booking(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calcom.Client.EventTypes do
    @spec list_event_types(map(), String.t()) :: {:error, term()} | {:ok, [map()] | map()}
  end

  public_api Jido.Connect.Calcom.Client.Response do
    @spec handle_cancel_booking_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_create_webhook_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_delete_webhook_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_event_types_response(term()) :: {:error, term()} | {:ok, [map()] | map()}
    @spec handle_get_booking_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_list_bookings_response(term()) :: {:error, term()} | {:ok, [map()] | map()}
    @spec handle_list_webhooks_response(term()) :: {:error, term()} | {:ok, [map()] | map()}
    @spec handle_reschedule_booking_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Calcom.Client.Transport do
    @function api_request: 1
    @function handle_error_response: 1
    @spec api_request(String.t(), keyword()) :: Req.Request.t()
    @spec api_version(atom()) :: String.t()
    @spec base_url() :: String.t()
    @spec handle_error_response(term(), keyword()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
  end

  public_api Jido.Connect.Calcom.Client.Webhooks do
    @spec create_webhook(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_webhook(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_webhooks(map(), String.t()) :: {:error, term()} | {:ok, [map()] | map()}
  end

  public_api Jido.Connect.Calcom.Client do
    @function cancel_booking: 2
    @function create_webhook: 2
    @function delete_webhook: 2
    @function get_booking: 2
    @function list_bookings: 2
    @function list_event_types: 2
    @function list_webhooks: 2
    @function reschedule_booking: 2
  end

  public_api Jido.Connect.Calcom.EventType do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct booking_url: :optional,
            description: :optional,
            hidden: :optional,
            id: :required,
            is_instant_event: :optional,
            length_in_minutes: :optional,
            metadata: :optional,
            owner_id: :optional,
            seats_per_time_slot: :optional,
            slug: :optional,
            team_id: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Calcom.EventType{
            booking_url: binary() | nil | nil,
            description: binary() | nil | nil,
            hidden: boolean(),
            id: integer(),
            is_instant_event: boolean(),
            length_in_minutes: integer() | nil | nil,
            metadata: map(),
            owner_id: integer() | nil | nil,
            seats_per_time_slot: integer() | nil | nil,
            slug: binary() | nil | nil,
            team_id: integer() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Calcom.Normalizer do
    @spec booking(term()) :: {:error, term()} | {:ok, map()}
    @spec bookings(term()) :: {:error, term()} | {:ok, map()}
    @spec event_type(term()) :: {:error, term()} | {:ok, map()}
    @spec event_types(term()) :: {:error, term()} | {:ok, [map()]}
    @spec webhook(term()) :: {:error, term()} | {:ok, map()}
    @spec webhooks(term()) :: {:error, term()} | {:ok, [map()]}
  end

  public_api Jido.Connect.Calcom.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Calcom.Webhook do
    @function normalize_event: 1
    @function normalize_signal: 1
    @function normalize_signal: 2
    @function verify_delivery: 3
    @function verify_delivery: 4
    @function verify_request: 3
    @function verify_signature: 3
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active: :optional,
            id: :optional,
            metadata: :optional,
            payload_template: :optional,
            subscriber_url: :optional,
            triggers: :optional
    @type t() :: %Jido.Connect.Calcom.Webhook{
            active: boolean(),
            id: integer() | nil | nil,
            metadata: map(),
            payload_template: binary() | nil | nil,
            subscriber_url: binary() | nil | nil,
            triggers: [binary()]
          }
  end

  public_api Jido.Connect.Calcom do
    @function booking_pack: 0
    @function full_pack: 0
    @function reader_pack: 0
    @function webhook_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
