defmodule Jido.Connect.Zot.Handlers.Triggers.ImageLintFailedWebhook do
  @moduledoc false
  def normalize_signal(delivery) do
    Jido.Connect.Zot.Webhook.Normalizer.normalize_signal(delivery, "zot.image.lint_failed")
  end
end
