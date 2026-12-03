defmodule Jido.Connect.PostHog.WebhookTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.{Error, WebhookDelivery}
  alias Jido.Connect.PostHog.Webhook

  doctest Webhook

  @now 1_796_306_853
  @secret "whsec_" <> Base.encode64("a-thirty-two-byte-signing-key!!!")

  @body Jason.encode!(%{
          id: "6720dfd3-daf0-5f80-a411-da79f6f351ca",
          type: "logs_alert.firing",
          timestamp: "2026-12-01T10:03:00+00:00",
          data: %{
            alert_id: "01a22c52-aa3f-7e01-81b5-be6fb2ee43b5",
            alert_name: "error-fatal",
            alert_url: "https://eu.posthog.com/project/1/logs/alerts/01a22c52",
            logs_url: "https://eu.posthog.com/project/1/logs",
            result_count: 4,
            threshold_count: 3,
            threshold_operator: "above",
            window_minutes: 10,
            service_names: ["checkout"],
            severity_levels: ["error", "fatal"]
          }
        })

  defp headers(body, opts \\ []) do
    id = Keyword.get(opts, :id, "42a230cf-5575-4a16-92b6-67c3d2f23d07")
    timestamp = Keyword.get(opts, :timestamp, @now)
    "whsec_" <> encoded = Keyword.get(opts, :secret, @secret)

    signature =
      :hmac
      |> :crypto.mac(:sha256, Base.decode64!(encoded), "#{id}.#{timestamp}.#{body}")
      |> Base.encode64()

    %{
      "webhook-id" => id,
      "webhook-timestamp" => to_string(timestamp),
      "webhook-signature" => "v1,#{signature}",
      "x-posthog-webhook-version" => "1"
    }
  end

  test "verifies a Standard Webhooks signature and builds a delivery" do
    assert {:ok, %WebhookDelivery{} = delivery} =
             Webhook.verify_delivery(@body, headers(@body), @secret, now: @now)

    assert delivery.provider == :posthog
    assert delivery.delivery_id == "42a230cf-5575-4a16-92b6-67c3d2f23d07"
    assert delivery.event == "logs_alert.firing"
    assert delivery.payload["data"]["alert_name"] == "error-fatal"
  end

  test "attaches the normalized log alert signal with delivery metadata" do
    assert {:ok, %WebhookDelivery{normalized_signal: signal}} =
             Webhook.verify_delivery(@body, headers(@body), @secret, now: @now)

    assert %{state: "firing", alert_id: "01a22c52-aa3f-7e01-81b5-be6fb2ee43b5"} = signal

    assert %{provider: :posthog, event: "logs_alert.firing", duplicate?: false} =
             signal.delivery

    assert signal.delivery.id == "42a230cf-5575-4a16-92b6-67c3d2f23d07"
  end

  test "keeps a verified delivery without a signal for unsupported events" do
    body = @body |> Jason.decode!() |> Map.put("type", "insight_alert.firing") |> Jason.encode!()

    assert {:ok, %WebhookDelivery{event: "insight_alert.firing", normalized_signal: nil}} =
             Webhook.verify_delivery(body, headers(body), @secret, now: @now)
  end

  test "flags a delivery id that was already seen" do
    assert {:ok, %WebhookDelivery{duplicate?: true}} =
             Webhook.verify_delivery(@body, headers(@body), @secret,
               now: @now,
               seen_delivery_ids: ["42a230cf-5575-4a16-92b6-67c3d2f23d07"]
             )
  end

  test "signs the timestamp header as sent, not its parsed integer" do
    signed = headers(@body, timestamp: "0#{@now}")

    assert :ok = Webhook.verify_signature(@body, signed, @secret, now: @now)
  end

  test "accepts any v1 entry in a multi-signature header" do
    signed = headers(@body)
    rotated = Map.update!(signed, "webhook-signature", &("v1,bm9wZQ== " <> &1))

    assert :ok = Webhook.verify_signature(@body, rotated, @secret, now: @now)
  end

  test "rejects a tampered body" do
    signed = headers(@body)

    assert {:error, %Error.AuthError{reason: :invalid_signature}} =
             Webhook.verify_signature(@body <> " ", signed, @secret, now: @now)
  end

  test "rejects a signature made with another secret" do
    other = "whsec_" <> Base.encode64("another-thirty-two-byte-key!!!!!")

    assert {:error, %Error.AuthError{reason: :invalid_signature}} =
             Webhook.verify_signature(@body, headers(@body, secret: other), @secret, now: @now)
  end

  test "rejects an unsigned delivery" do
    unsigned = Map.drop(headers(@body), ["webhook-signature"])

    assert {:error, %Error.AuthError{reason: :invalid_signature}} =
             Webhook.verify_signature(@body, unsigned, @secret, now: @now)
  end

  test "rejects a stale timestamp" do
    stale = headers(@body, timestamp: @now - 301)

    assert {:error, %Error.AuthError{reason: :stale_timestamp}} =
             Webhook.verify_signature(@body, stale, @secret, now: @now)
  end

  test "requires a secret" do
    assert {:error, %Error.AuthError{reason: :missing_signing_secret}} =
             Webhook.verify_signature(@body, headers(@body), "", now: @now)
  end

  test "normalizes a resolved log alert" do
    payload = @body |> Jason.decode!() |> Map.put("type", "logs_alert.resolved")

    assert {:ok,
            %{state: "resolved", alert_name: "error-fatal", severity_levels: ["error", "fatal"]}} =
             Webhook.normalize_signal("logs_alert.resolved", payload)
  end

  test "rejects unsupported events" do
    assert {:error, %Error.ProviderError{reason: :unsupported_event}} =
             Webhook.normalize_signal("insight_alert.firing", Jason.decode!(@body))
  end
end
