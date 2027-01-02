defmodule Jido.Connect.Zot.Webhook.Normalizer do
  @moduledoc false
  alias Jido.Connect.{Error, Sanitizer, WebhookDelivery}
  alias Jido.Connect.Zot.Webhook.CloudEvent

  @events ~w(repository.created image.updated image.deleted image.lint_failed image.scanned)
  @strings ~w(name reference digest mediaType)
  @counts ~w(count fixableCount unknownCount lowCount mediumCount highCount criticalCount)

  def event(type, prefix) when is_binary(prefix) and prefix != "" do
    Enum.find_value(@events, fn suffix ->
      if type == prefix <> "." <> suffix, do: "zot." <> suffix
    end)
  end

  def event(_type, _prefix), do: nil

  # Only documented fields are retained. In particular, Zot's manifest is a JSON
  # string that may contain arbitrary annotations and must not enter deliveries.
  def data(_data, nil), do: {:ok, %{}}

  def data(data, _event) do
    with true <- is_binary(data["name"]) and data["name"] != "",
         true <- Enum.all?(@strings, &optional_string?(data[&1])),
         true <- optional_object?(data["actor"], ~w(name)),
         true <- optional_object?(data["request"], ~w(addr method useragent)),
         true <- valid_summary?(data["summary"]) do
      safe = data |> Map.take(@strings) |> Map.reject(fn {_k, v} -> is_nil(v) end)
      safe = put_object(safe, "actor", data["actor"], ~w(name))
      safe = put_object(safe, "request", data["request"], ~w(addr method useragent))
      safe = put_object(safe, "summary", data["summary"], @counts ++ ["maxSeverity"])
      {:ok, Sanitizer.sanitize(safe, :telemetry)}
    else
      _other -> CloudEvent.invalid()
    end
  end

  def normalize_signal(delivery, expected \\ nil)

  def normalize_signal(%WebhookDelivery{provider: :zot, event: event} = delivery, expected)
      when not is_nil(event) do
    if event in Enum.map(@events, &("zot." <> &1)) and (is_nil(expected) or expected == event) do
      payload = delivery.payload
      data = payload["data"]

      signal = %{
        event: event,
        source: delivery.source,
        event_id: delivery.delivery_id,
        time: payload["time"],
        repository: data["name"],
        reference: data["reference"],
        digest: data["digest"],
        media_type: data["mediaType"],
        actor: data["actor"],
        request: data["request"],
        summary: data["summary"],
        delivery: %{
          provider: :zot,
          id: delivery.delivery_id,
          duplicate?: delivery.duplicate?,
          received_at: delivery.received_at,
          dedupe_key: delivery.metadata.dedupe_key
        }
      }

      # Data has already been bounded by data/2. Routing and dedupe identities
      # must remain exact even when a configured source exceeds display limits.
      identity_bytes = max(512, byte_size(delivery.metadata.dedupe_key))

      {:ok,
       signal
       |> Map.reject(fn {_key, value} -> is_nil(value) end)
       |> Sanitizer.sanitize(:telemetry, max_binary: identity_bytes)}
    else
      unsupported()
    end
  end

  def normalize_signal(_delivery, _expected), do: unsupported()

  defp unsupported,
    do:
      {:error,
       Error.provider("Unsupported Zot webhook event", provider: :zot, reason: :unsupported_event)}

  defp optional_string?(nil), do: true
  defp optional_string?(value), do: is_binary(value)
  defp optional_object?(nil, _fields), do: true

  defp optional_object?(value, fields) when is_map(value),
    do: Enum.all?(fields, &optional_string?(value[&1]))

  defp optional_object?(_value, _fields), do: false
  defp valid_summary?(nil), do: true

  defp valid_summary?(value) when is_map(value) do
    Enum.all?(@counts, fn key ->
      is_nil(value[key]) or (is_integer(value[key]) and value[key] >= 0)
    end) and optional_string?(value["maxSeverity"])
  end

  defp valid_summary?(_value), do: false
  defp put_object(map, _key, nil, _fields), do: map
  defp put_object(map, key, value, fields), do: Map.put(map, key, Map.take(value, fields))
end
