defmodule Jido.Connect.PostHog.Handlers.Triggers.LogAlertWebhook do
  @moduledoc false

  alias Jido.Connect.PostHog.Webhook

  defdelegate normalize_signal(delivery), to: Webhook
end
