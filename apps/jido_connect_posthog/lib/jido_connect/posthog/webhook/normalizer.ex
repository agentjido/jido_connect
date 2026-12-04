defmodule Jido.Connect.PostHog.Webhook.Normalizer do
  @moduledoc false

  alias Jido.Connect.{Data, Error, WebhookDelivery}

  @v1_events ~w(logs_alert.firing logs_alert.resolved)
  @v2_events ~w(logs_alert.firing logs_alert.resolved logs_alert.errored logs_alert.broken)
  @v1_fields ~w(alert_id alert_name alert_url logs_url result_count threshold_count
                threshold_operator window_minutes service_names severity_levels)a
  @v2_only_fields %{fingerprint: nil, summary: nil, description: nil, error: nil}

  @doc """
  Returns the delivery event name.

  v1 payloads carry it as `type`. v2 (Alertmanager) payloads are named
  `<posthog_source_kind>_alert.<posthog_event_kind>` from the alert labels, so
  both versions share the `logs_alert.*` names.
  """
  @spec event(map()) :: String.t() | nil
  def event(%{"alerts" => [alert | _rest]}) when is_map(alert) do
    labels = Data.get(alert, "labels") || %{}

    case {Data.get(labels, "posthog_source_kind"), Data.get(labels, "posthog_event_kind")} do
      {source, kind} when is_binary(source) and is_binary(kind) -> "#{source}_alert.#{kind}"
      _other -> nil
    end
  end

  def event(payload) when is_map(payload), do: Data.get(payload, "type")

  @spec normalize_signal(WebhookDelivery.t()) :: {:ok, map()} | {:error, Error.error()}
  def normalize_signal(%WebhookDelivery{event: event, payload: payload} = delivery) do
    with {:ok, signal} <- normalize_signal(event, payload) do
      {:ok, Map.put(signal, :delivery, delivery_metadata(delivery))}
    end
  end

  @spec normalize_signal(String.t() | nil, map()) :: {:ok, map()} | {:error, Error.error()}
  def normalize_signal(event, %{"alerts" => [alert | _rest]})
      when event in @v2_events and is_map(alert) do
    "logs_alert." <> state = event
    labels = Data.get(alert, "labels") || %{}
    annotations = Data.get(alert, "annotations") || %{}
    resolved? = Data.get(alert, "status") == "resolved"

    {:ok,
     %{
       state: state,
       alert_id: Data.get(labels, "posthog_configuration_id"),
       alert_name: Data.get(labels, "alertname"),
       alert_url: Data.get(alert, "generatorURL"),
       logs_url: nil,
       result_count: integer(Data.get(annotations, "value")),
       threshold_count: nil,
       threshold_operator: nil,
       window_minutes: nil,
       service_names: labels |> Data.get("service_name") |> List.wrap(),
       severity_levels: labels |> Data.get("severity_text") |> List.wrap(),
       timestamp: Data.get(alert, if(resolved?, do: "endsAt", else: "startsAt")),
       fingerprint: Data.get(alert, "fingerprint"),
       summary: Data.get(annotations, "summary"),
       description: Data.get(annotations, "description"),
       error: Data.get(annotations, "error")
     }}
  end

  def normalize_signal(event, %{"data" => data} = payload)
      when event in @v1_events and is_map(data) do
    "logs_alert." <> state = event

    fields = Map.new(@v1_fields, &{&1, Data.get(data, Atom.to_string(&1))})

    {:ok,
     fields
     |> Map.update!(:service_names, &List.wrap/1)
     |> Map.update!(:severity_levels, &List.wrap/1)
     |> Map.merge(@v2_only_fields)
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

  # The v2 `value` annotation is formatted with Python's `%g`, e.g. "4" or
  # "1e+06". Only whole numbers are counts.
  defp integer(value) when is_binary(value) do
    case Float.parse(value) do
      {number, ""} when number == trunc(number) -> trunc(number)
      _other -> nil
    end
  end

  defp integer(_value), do: nil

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
