defmodule Jido.Connect.PostHog.Webhook.Verification do
  @moduledoc false

  alias Jido.Connect.{Error, Security, WebhookDelivery}
  alias Jido.Connect.PostHog.Webhook.Normalizer
  alias Jido.Connect.Webhook, as: CoreWebhook

  @max_skew_seconds 60 * 5
  @hub_signature_header "x-hub-signature-256"

  @spec parse_headers(map()) :: %{id: term(), timestamp: term(), signature: term()}
  def parse_headers(headers) when is_map(headers) do
    %{
      id: header(headers, "webhook-id"),
      timestamp: header(headers, "webhook-timestamp"),
      signature: header(headers, "webhook-signature")
    }
  end

  @spec verify_signature(binary(), map(), String.t() | nil, keyword()) ::
          :ok | {:error, Error.AuthError.t()}
  def verify_signature(body, headers, signing_secret, opts \\ [])

  def verify_signature(_body, _headers, secret, _opts) when secret in [nil, ""] do
    {:error,
     Error.auth("PostHog webhook signing secret is required", reason: :missing_signing_secret)}
  end

  def verify_signature(body, headers, signing_secret, opts)
      when is_binary(body) and is_map(headers) and is_binary(signing_secret) do
    case Keyword.get(opts, :signature_format, :standard_webhooks) do
      :standard_webhooks ->
        verify_standard_webhooks(body, headers, signing_secret, opts)

      :hmac_sha256 ->
        verify_hub_signature(body, headers, signing_secret)

      {:header, name} when is_binary(name) and name != "" ->
        verify_secret_header(headers, name, signing_secret)

      format ->
        {:error,
         Error.auth("PostHog webhook signature format is not supported",
           reason: :unsupported_signature_format,
           details: %{signature_format: format}
         )}
    end
  end

  # Standard Webhooks: base64 HMAC-SHA256 over `id.timestamp.body`.
  defp verify_standard_webhooks(body, headers, signing_secret, opts) do
    parsed = parse_headers(headers)
    now = Keyword.get(opts, :now, System.system_time(:second))

    with {:ok, id} <- require_header(parsed.id, :missing_webhook_id),
         {:ok, signatures} <- signatures(parsed.signature),
         {:ok, timestamp} <- parse_timestamp(parsed.timestamp),
         :ok <- reject_replay(timestamp, now),
         {:ok, key} <- signing_key(signing_secret) do
      # Sign the timestamp header exactly as sent, not its parsed integer.
      expected =
        :hmac
        |> :crypto.mac(:sha256, key, "#{id}.#{parsed.timestamp}.#{body}")
        |> Base.encode64()

      if Enum.any?(signatures, &Security.secure_compare?(&1, expected)),
        do: :ok,
        else: invalid_signature()
    end
  end

  # "HMAC-SHA256 of the body": hex digest in `X-Hub-Signature-256: sha256=<hex>`.
  # No timestamp is signed, so replay protection rests on `webhook-id` dedupe.
  defp verify_hub_signature(body, headers, signing_secret) do
    CoreWebhook.verify_hmac_sha256(body, header(headers, @hub_signature_header), signing_secret,
      prefix: "sha256=",
      missing_signature_reason: :invalid_signature,
      missing_signature_message: "PostHog webhook signature is invalid",
      invalid_signature_message: "PostHog webhook signature is invalid"
    )
  end

  # Secret header: PostHog sends the stored value exactly as entered.
  defp verify_secret_header(headers, name, secret) do
    case header(headers, name) do
      value when is_binary(value) ->
        if Security.secure_compare?(value, secret), do: :ok, else: invalid_signature()

      _missing ->
        invalid_signature()
    end
  end

  @spec verify_request(binary(), map(), String.t() | nil, keyword()) ::
          {:ok, map()} | {:error, Error.error()}
  def verify_request(body, headers, signing_secret, opts \\ []) do
    with {:ok, delivery} <- verify_delivery(body, headers, signing_secret, opts) do
      {:ok, delivery.payload}
    end
  end

  @spec verify_delivery(binary(), map(), String.t() | nil, keyword()) ::
          {:ok, WebhookDelivery.t()} | {:error, Error.error()}
  def verify_delivery(body, headers, signing_secret, opts \\ []) do
    with :ok <- verify_signature(body, headers, signing_secret, opts),
         {:ok, payload} <- decode_body(body),
         headers = stored_headers(headers, opts),
         delivery_id = header(headers, "webhook-id"),
         {:ok, delivery} <-
           WebhookDelivery.verified(:posthog, %{
             delivery_id: delivery_id,
             event: Normalizer.event(payload),
             headers: headers,
             payload: payload,
             duplicate?:
               CoreWebhook.duplicate?(delivery_id, Keyword.get(opts, :seen_delivery_ids, [])),
             metadata: %{webhook_version: header(headers, "x-posthog-webhook-version")}
           }) do
      {:ok, Normalizer.maybe_put_normalized_signal(delivery)}
    end
  end

  # A secret header is the credential itself, so the delivery never keeps it.
  defp stored_headers(headers, opts) do
    case Keyword.get(opts, :signature_format) do
      {:header, name} ->
        Map.reject(headers, fn {key, _value} -> header_key(key) == header_key(name) end)

      _other ->
        headers
    end
  end

  defp header_key(key), do: key |> to_string() |> String.downcase() |> String.replace("_", "-")

  defp require_header(value, _reason) when is_binary(value) and value != "", do: {:ok, value}

  defp require_header(_value, reason) do
    {:error, Error.auth("PostHog webhook header is missing", reason: reason)}
  end

  # The header may carry several space-separated signatures (key rotation);
  # only `v1` entries are HMAC-SHA256.
  defp signatures(header) when is_binary(header) and header != "" do
    case for "v1," <> sig <- String.split(header, " ", trim: true), do: sig do
      [] -> invalid_signature()
      sigs -> {:ok, sigs}
    end
  end

  defp signatures(_header), do: invalid_signature()

  defp parse_timestamp(timestamp) when is_binary(timestamp) and timestamp != "" do
    case Integer.parse(timestamp) do
      {integer, ""} ->
        {:ok, integer}

      _other ->
        {:error, Error.auth("PostHog webhook timestamp is invalid", reason: :invalid_timestamp)}
    end
  end

  defp parse_timestamp(_timestamp) do
    {:error, Error.auth("PostHog webhook timestamp is required", reason: :missing_timestamp)}
  end

  defp reject_replay(timestamp, now) do
    if abs(now - timestamp) <= @max_skew_seconds,
      do: :ok,
      else: {:error, Error.auth("PostHog webhook timestamp is stale", reason: :stale_timestamp)}
  end

  defp signing_key("whsec_" <> encoded) do
    case Base.decode64(encoded) do
      {:ok, key} ->
        {:ok, key}

      :error ->
        {:error, Error.auth("PostHog webhook secret is not base64", reason: :invalid_secret)}
    end
  end

  defp signing_key(secret), do: {:ok, secret}

  defp invalid_signature do
    {:error, Error.auth("PostHog webhook signature is invalid", reason: :invalid_signature)}
  end

  defp decode_body(body) do
    case CoreWebhook.decode_json(body,
           provider: :posthog,
           message: "PostHog webhook payload is invalid JSON"
         ) do
      {:ok, payload} when is_map(payload) ->
        {:ok, payload}

      {:ok, _not_a_map} ->
        {:error,
         Error.provider("PostHog webhook payload is not an object",
           provider: :posthog,
           reason: :invalid_payload
         )}

      error ->
        error
    end
  end

  defp header(headers, key), do: CoreWebhook.header(headers, key)
end
