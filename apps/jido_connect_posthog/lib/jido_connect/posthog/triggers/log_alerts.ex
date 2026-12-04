defmodule Jido.Connect.PostHog.Triggers.LogAlerts do
  @moduledoc false

  use Spark.Dsl.Fragment, of: Jido.Connect

  triggers do
    webhook :log_alert do
      id("posthog.log_alert.changed")
      resource(:log_alert)
      verb(:watch)
      data_classification(:workspace_metadata)
      label("Log alert fired or resolved")

      description(
        "Receive PostHog log alert destination deliveries when an alert fires, resolves, errors, or breaks."
      )

      verification(%{
        kind: :posthog_destination,
        signature_formats: [:standard_webhooks, :hmac_sha256, :secret_header],
        default_signature_format: :standard_webhooks,
        id_header: "webhook-id",
        timestamp_header: "webhook-timestamp",
        signature_header: "webhook-signature",
        hmac_signature_header: "x-hub-signature-256",
        version_header: "x-posthog-webhook-version"
      })

      dedupe(%{key: [:alert_id, :state, :timestamp]})
      handler(Jido.Connect.PostHog.Handlers.Triggers.LogAlertWebhook)

      access do
        auth([:project_api_key, :personal_api_key, :oauth2_user], default: :project_api_key)
      end

      signal do
        field(:state, :string)
        field(:alert_id, :string)
        field(:alert_name, :string)
        field(:alert_url, :string)
        field(:logs_url, :string)
        field(:result_count, :integer)
        field(:threshold_count, :integer)
        field(:threshold_operator, :string)
        field(:window_minutes, :integer)
        field(:service_names, {:array, :string})
        field(:severity_levels, {:array, :string})
        field(:timestamp, :string)
        field(:fingerprint, :string)
        field(:summary, :string)
        field(:description, :string)
        field(:error, :string)
      end
    end
  end
end
