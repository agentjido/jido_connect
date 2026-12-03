defmodule Jido.Connect.PostHog.Webhook do
  @moduledoc """
  Pure helpers for PostHog signed webhook verification and alert normalization.

  PostHog signs destination deliveries with the
  [Standard Webhooks](https://www.standardwebhooks.com/) scheme when the
  destination has a signing secret:

    * `webhook-id` — the delivery id, stable across retries;
    * `webhook-timestamp` — unix seconds;
    * `webhook-signature` — space-separated `v1,<base64 HMAC-SHA256>` entries
      over `"<id>.<timestamp>.<raw body>"`.

  A `whsec_`-prefixed secret is base64-decoded into the HMAC key, as the spec
  prescribes; any other secret is used as raw bytes. Timestamps outside a
  ±5-minute window are rejected. Pass `now: unix_seconds` to pin the clock in
  tests.

  Log alerts arrive with the v1 payload (`X-PostHog-Webhook-Version: 1`):

      %{"id" => "...", "type" => "logs_alert.firing", "timestamp" => "...",
        "data" => %{"alert_id" => "...", "alert_name" => "...", ...}}

  `verify_delivery/4` attaches the normalized signal for `logs_alert.firing`
  and `logs_alert.resolved` deliveries; `normalize_signal/2` rejects any other
  event with `reason: :unsupported_event`.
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
         timestamp: "2026-12-01T10:03:00+00:00"
       }}
  """
  defdelegate normalize_signal(event, payload), to: Normalizer
end
