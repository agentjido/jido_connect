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

  describe "v2 Alertmanager payloads" do
    @alert_id "019a8f2e-6b1d-7c3a-9e4f-0a1b2c3d4e5f"

    defp v2_body(kind, opts \\ []) do
      status = if kind == "resolved", do: "resolved", else: "firing"

      labels = %{
        "alertname" => "error-fatal",
        "posthog_configuration_id" => @alert_id,
        "posthog_source_kind" => Keyword.get(opts, :source, "logs"),
        "posthog_event_kind" => kind,
        "service_name" => "checkout"
      }

      annotations = %{
        "summary" => "error-fatal is #{kind}",
        "description" => "Service: checkout",
        "value" => "4",
        "posthog_summary" => "error-fatal is #{kind}"
      }

      Jason.encode!(%{
        "version" => "4",
        "groupKey" => "#{@alert_id}:checkout",
        "truncatedAlerts" => 0,
        "status" => status,
        "receiver" => "posthog",
        "groupLabels" =>
          Map.take(labels, ~w(alertname posthog_configuration_id posthog_source_kind)),
        "commonLabels" => labels,
        "commonAnnotations" => annotations,
        "externalURL" => "https://us.posthog.com",
        "alerts" => [
          %{
            "status" => status,
            "labels" => labels,
            "annotations" => annotations,
            "startsAt" => "2026-11-05T12:00:00+00:00",
            "endsAt" =>
              if(status == "resolved",
                do: "2026-11-05T12:30:00+00:00",
                else: "0001-01-01T00:00:00Z"
              ),
            "generatorURL" => "https://us.posthog.com/project/1/logs/alerts/#{@alert_id}",
            "fingerprint" => "3f1c9a0b2d4e6f78"
          }
        ]
      })
    end

    defp v2_headers(body), do: Map.put(headers(body), "x-posthog-webhook-version", "2")

    test "normalizes a firing delivery" do
      body = v2_body("firing")

      assert {:ok,
              %WebhookDelivery{event: "logs_alert.firing", normalized_signal: signal} = delivery} =
               Webhook.verify_delivery(body, v2_headers(body), @secret, now: @now)

      assert delivery.metadata.webhook_version == "2"

      assert %{
               state: "firing",
               alert_id: @alert_id,
               alert_name: "error-fatal",
               alert_url: "https://us.posthog.com/project/1/logs/alerts/" <> _,
               result_count: 4,
               service_names: ["checkout"],
               severity_levels: [],
               timestamp: "2026-11-05T12:00:00+00:00",
               fingerprint: "3f1c9a0b2d4e6f78",
               summary: "error-fatal is firing",
               description: "Service: checkout",
               error: nil
             } = signal
    end

    test "normalizes a resolved delivery with its end time" do
      body = v2_body("resolved")

      assert {:ok, %WebhookDelivery{event: "logs_alert.resolved", normalized_signal: signal}} =
               Webhook.verify_delivery(body, v2_headers(body), @secret, now: @now)

      assert %{state: "resolved", timestamp: "2026-11-05T12:30:00+00:00"} = signal
      assert signal.fingerprint == "3f1c9a0b2d4e6f78"
    end

    test "parses %g-formatted counts, including scientific notation" do
      payload = Jason.decode!(v2_body("firing"))

      for {value, count} <- [
            {"4", 4},
            {"1e+06", 1_000_000},
            {"1.5e+07", 15_000_000},
            {"4.5", nil},
            {"nan", nil}
          ] do
        payload =
          update_in(
            payload,
            ["alerts", Access.at(0), "annotations"],
            &Map.put(&1, "value", value)
          )

        assert {:ok, %{result_count: ^count}} =
                 Webhook.normalize_signal("logs_alert.firing", payload)
      end
    end

    test "normalizes errored and broken alerts" do
      for kind <- ["errored", "broken"] do
        assert {:ok, %{state: ^kind}} =
                 Webhook.normalize_signal("logs_alert." <> kind, Jason.decode!(v2_body(kind)))
      end
    end

    test "keeps non-log alert sources without a signal" do
      body = v2_body("firing", source: "insights")

      assert {:ok, %WebhookDelivery{event: "insights_alert.firing", normalized_signal: nil}} =
               Webhook.verify_delivery(body, v2_headers(body), @secret, now: @now)
    end
  end

  describe "signature formats" do
    @hub_secret "a-signing-secret-of-24+-chars"

    defp hub_headers(body, secret) do
      digest = :hmac |> :crypto.mac(:sha256, secret, body) |> Base.encode16(case: :lower)

      %{
        "webhook-id" => "hub-delivery-1",
        "x-hub-signature-256" => "sha256=" <> digest,
        "x-posthog-webhook-version" => "2"
      }
    end

    test "verifies an X-Hub-Signature-256 hex HMAC" do
      assert {:ok, %WebhookDelivery{delivery_id: "hub-delivery-1", event: "logs_alert.firing"}} =
               Webhook.verify_delivery(@body, hub_headers(@body, @hub_secret), @hub_secret,
                 signature_format: :hmac_sha256
               )
    end

    test "rejects a tampered or unsigned X-Hub-Signature-256 delivery" do
      signed = hub_headers(@body, @hub_secret)

      assert {:error, %Error.AuthError{reason: :invalid_signature}} =
               Webhook.verify_signature(@body <> " ", signed, @hub_secret,
                 signature_format: :hmac_sha256
               )

      assert {:error, %Error.AuthError{reason: :invalid_signature}} =
               Webhook.verify_signature(
                 @body,
                 Map.delete(signed, "x-hub-signature-256"),
                 @hub_secret,
                 signature_format: :hmac_sha256
               )
    end

    test "does not accept a Standard Webhooks signature when hex HMAC is configured" do
      assert {:error, %Error.AuthError{reason: :invalid_signature}} =
               Webhook.verify_signature(@body, headers(@body), @secret,
                 signature_format: :hmac_sha256
               )
    end

    test "verifies a secret header and has no delivery id without webhook-id" do
      headers = %{"Authorization" => "Bearer s3cret", "x-posthog-webhook-version" => "2"}

      assert {:ok, %WebhookDelivery{delivery_id: nil, event: "logs_alert.firing"}} =
               Webhook.verify_delivery(@body, headers, "Bearer s3cret",
                 signature_format: {:header, "authorization"}
               )
    end

    test "does not keep a custom secret header on the delivery" do
      headers = %{"X_Review_Key" => "s3cret-value", "x-posthog-webhook-version" => "2"}

      assert {:ok, %WebhookDelivery{} = delivery} =
               Webhook.verify_delivery(@body, headers, "s3cret-value",
                 signature_format: {:header, "x-review-key"}
               )

      assert delivery.headers == %{"x-posthog-webhook-version" => "2"}
      refute inspect(delivery) =~ "s3cret-value"
      refute inspect(WebhookDelivery.to_public_map(delivery)) =~ "s3cret-value"
    end

    test "excludes the secret before reading delivery metadata" do
      for header <- ["Webhook_ID", "X-PostHog-Webhook-Version"] do
        assert {:ok, %WebhookDelivery{} = delivery} =
                 Webhook.verify_delivery(@body, %{header => "test-credential"}, "test-credential",
                   signature_format: {:header, header}
                 )

        assert delivery.headers == %{}
        assert delivery.delivery_id == nil
        assert delivery.metadata.webhook_version == nil
        refute inspect(delivery) =~ "test-credential"
      end
    end

    test "rejects a wrong or missing secret header" do
      format = {:header, "x-posthog-token"}

      assert {:error, %Error.AuthError{reason: :invalid_signature}} =
               Webhook.verify_signature(@body, %{"x-posthog-token" => "nope"}, "s3cret",
                 signature_format: format
               )

      assert {:error, %Error.AuthError{reason: :invalid_signature}} =
               Webhook.verify_signature(@body, %{}, "s3cret", signature_format: format)
    end

    test "rejects an unknown signature format" do
      assert {:error, %Error.AuthError{reason: :unsupported_signature_format}} =
               Webhook.verify_signature(@body, headers(@body), @secret, signature_format: :md5)
    end
  end
end
