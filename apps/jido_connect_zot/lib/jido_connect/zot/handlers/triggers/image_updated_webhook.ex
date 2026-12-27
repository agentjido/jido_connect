defmodule Jido.Connect.Zot.Handlers.Triggers.ImageUpdatedWebhook do
  @moduledoc false
  def normalize_signal(delivery) do
    Jido.Connect.Zot.Webhook.Normalizer.normalize_signal(delivery, "zot.image.updated")
  end
end
