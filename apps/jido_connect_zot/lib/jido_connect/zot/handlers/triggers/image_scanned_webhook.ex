defmodule Jido.Connect.Zot.Handlers.Triggers.ImageScannedWebhook do
  @moduledoc false
  def normalize_signal(delivery) do
    Jido.Connect.Zot.Webhook.Normalizer.normalize_signal(delivery, "zot.image.scanned")
  end
end
