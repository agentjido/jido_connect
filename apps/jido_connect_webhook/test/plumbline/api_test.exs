defmodule JidoConnectWebhook.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.InboundWebhook.CapabilitySets do
    @spec all() :: [t()]
    @spec receiver() :: t()
    @spec verifier() :: t()
    @type t() :: %{id: atom(), capabilities: [atom()]}
  end

  public_api Jido.Connect.InboundWebhook.Normalizer do
    @spec dedupe_key(Jido.Connect.WebhookDelivery.t()) :: String.t() | nil
    @spec delivery_summary(Jido.Connect.WebhookDelivery.t()) :: map()
    @spec extract_headers(Jido.Connect.WebhookDelivery.t()) :: map()
    @spec extract_query(Jido.Connect.WebhookDelivery.t()) :: map()
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t()) :: {:ok, map()}
  end

  public_api Jido.Connect.InboundWebhook.TriggerPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec receiver() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.InboundWebhook.Verification do
    @function verify_delivery: 4
    @function verify_request: 4
    @spec duplicate?(String.t() | nil, [String.t()]) :: boolean()
    @spec extract_replay_id(map(), Jido.Connect.InboundWebhook.VerificationProfile.t()) ::
            String.t() | nil
    @spec parse_headers(map(), Jido.Connect.InboundWebhook.VerificationProfile.t()) :: %{
            signature: String.t() | nil,
            timestamp: String.t() | nil,
            replay_id: String.t() | nil
          }
    @spec redacted_error(Jido.Connect.Error.error()) :: map()
    @spec verify_bearer(String.t() | nil, String.t() | nil) ::
            :ok | {:error, Jido.Connect.Error.AuthError.t()}
    @spec verify_by_mode(
            String.t(),
            String.t() | nil,
            String.t() | nil,
            Jido.Connect.InboundWebhook.VerificationProfile.t()
          ) :: :ok | {:error, Jido.Connect.Error.AuthError.t()}
    @spec verify_delivery(
            String.t(),
            map(),
            String.t() | nil,
            Jido.Connect.InboundWebhook.VerificationProfile.t(),
            keyword()
          ) :: {:error, Jido.Connect.Error.error()} | {:ok, Jido.Connect.WebhookDelivery.t()}
    @spec verify_request(
            String.t(),
            map(),
            String.t() | nil,
            Jido.Connect.InboundWebhook.VerificationProfile.t(),
            keyword()
          ) :: {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec verify_signature(
            String.t(),
            String.t() | nil,
            String.t() | nil,
            Jido.Connect.InboundWebhook.VerificationProfile.t()
          ) :: :ok | {:error, Jido.Connect.Error.AuthError.t()}
  end

  public_api Jido.Connect.InboundWebhook.VerificationProfile do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct digest_prefix: :optional,
            mode: :optional,
            replay_id_header: :optional,
            signature_header: :optional,
            timestamp_header: :optional,
            timestamp_tolerance_seconds: :optional
    @type t() :: %Jido.Connect.InboundWebhook.VerificationProfile{
            digest_prefix: binary(),
            mode: :bearer | :hmac | :unsigned,
            replay_id_header: binary() | nil | nil,
            signature_header: binary(),
            timestamp_header: binary() | nil | nil,
            timestamp_tolerance_seconds: integer() | nil | nil
          }
  end

  public_api Jido.Connect.InboundWebhook do
    @function capability_sets: 0
    @function receiver_capabilities: 0
    @function receiver_trigger_pack: 0
    @function trigger_packs: 0
    @function verifier_capabilities: 0
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
