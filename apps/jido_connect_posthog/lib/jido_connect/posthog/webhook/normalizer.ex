defmodule Jido.Connect.PostHog.Webhook.Normalizer do
  @moduledoc false

  alias Jido.Connect.{Data, Error, WebhookDelivery}

  @log_alert_events ~w(logs_alert.firing logs_alert.resolved)
  @log_alert_fields ~w(alert_id alert_name alert_url logs_url result_count threshold_count
                       threshold_operator window_minutes service_names severity_levels)a

  @spec normalize_signal(WebhookDelivery.t()) :: {:ok, map()} | {:error, Error.error()}
  def normalize_signal(%WebhookDelivery{event: event, payload: payload} = delivery) do
    with {:ok, signal} <- normalize_signal(event, payload) do
      {:ok, Map.put(signal, :delivery, delivery_metadata(delivery))}
    end
  end

  @spec normalize_signal(String.t() | nil, map()) :: {:ok, map()} | {:error, Error.error()}
  def normalize_signal(event, %{"data" => data} = payload)
      when event in @log_alert_events and is_map(data) do
    "logs_alert." <> state = event

    fields = Map.new(@log_alert_fields, &{&1, Data.get(data, Atom.to_string(&1))})

    {:ok,
     fields
     |> Map.update!(:service_names, &List.wrap/1)
     |> Map.update!(:severity_levels, &List.wrap/1)
     |> Map.merge(%{state: state, timestamp: Data.get(payload, "timestamp")})}
  end

  def normalize_signal(event, _payload) do
    {:error,
     Error.provider("Unsupported PostHog webhook event",
       provider: :posthog,
       reason: :unsupported_event,
       details: %{event: event}
     )}
  end

  @spec maybe_put_normalized_signal(WebhookDelivery.t()) :: WebhookDelivery.t()
  def maybe_put_normalized_signal(%WebhookDelivery{} = delivery) do
    case normalize_signal(delivery) do
      {:ok, signal} -> WebhookDelivery.put_signal(delivery, signal)
      {:error, _reason} -> delivery
    end
  end

  defp delivery_metadata(%WebhookDelivery{} = delivery) do
    Data.compact(%{
      provider: delivery.provider,
      event: delivery.event,
      id: delivery.delivery_id,
      duplicate?: delivery.duplicate?,
      received_at: delivery.received_at
    })
  end
end
