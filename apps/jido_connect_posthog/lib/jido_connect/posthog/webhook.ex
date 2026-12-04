defmodule Jido.Connect.PostHog.Webhook do
  @moduledoc """
  Pure helpers for PostHog webhook destination verification and log alert
  normalization.

  For a current PostHog destination, configure a custom secret header and
  pass its name with `signature_format:`.

    * `{:header, name}` — a secret header whose value must equal the secret.
    * `:standard_webhooks` (default) — [Standard Webhooks](https://www.standardwebhooks.com/):
      `webhook-id`, `webhook-timestamp` (unix seconds, ±5-minute window), and
      space-separated `v1,<base64 HMAC-SHA256>` entries in `webhook-signature`
      over `"<id>.<timestamp>.<raw body>"`. A `whsec_`-prefixed secret is
      base64-decoded into the HMAC key; any other secret is used as raw bytes.
      Pass `now: unix_seconds` to pin the clock in tests.
    * `:hmac_sha256` — `X-Hub-Signature-256: sha256=<hex HMAC-SHA256>` over
      the raw body. No timestamp is signed; dedupe on `webhook-id`.

  Log alerts arrive as v2 Alertmanager payloads (`X-PostHog-Webhook-Version: 2`,
  one alert in `alerts`) or legacy v1 payloads (`type` plus `data`). Both
  normalize to the same signal; v2 events are named
  `logs_alert.<posthog_event_kind>` (`firing`, `resolved`, `errored`,
  `broken`). Other events verify but carry no signal, and
  `normalize_signal/2` rejects them with `reason: :unsupported_event`.
  """

  alias Jido.Connect.PostHog.Webhook.{Normalizer, Verification}

  defdelegate parse_headers(headers), to: Verification
  defdelegate verify_signature(body, headers, signing_secret, opts \\ []), to: Verification
  defdelegate verify_request(body, headers, signing_secret, opts \\ []), to: Verification
  defdelegate verify_delivery(body, headers, signing_secret, opts \\ []), to: Verification

  @doc "Normalizes a verified delivery and adds `:delivery` metadata to the signal."
  defdelegate normalize_signal(delivery), to: Normalizer

  @doc """
  Normalizes a log-alert payload into an atom-keyed map. Every alert field is
  present, so the map matches the trigger's signal schema.

  ## Examples

      iex> Jido.Connect.PostHog.Webhook.normalize_signal("logs_alert.firing", %{
      ...>   "data" => %{"alert_id" => "a1", "alert_name" => "errors", "result_count" => 4},
      ...>   "timestamp" => "2026-12-01T10:03:00+00:00"
      ...> })
      {:ok,
       %{
         state: "firing",
         alert_id: "a1",
         alert_name: "errors",
         alert_url: nil,
         logs_url: nil,
         result_count: 4,
         threshold_count: nil,
         threshold_operator: nil,
         window_minutes: nil,
         service_names: [],
         severity_levels: [],
         timestamp: "2026-12-01T10:03:00+00:00",
         fingerprint: nil,
         summary: nil,
         description: nil,
         error: nil
       }}
  """
  defdelegate normalize_signal(event, payload), to: Normalizer
end
