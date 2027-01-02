defmodule Jido.Connect.Zot.Handlers.Triggers.ImageDeletedWebhook do
  @moduledoc false
  def normalize_signal(delivery) do
    Jido.Connect.Zot.Webhook.Normalizer.normalize_signal(delivery, "zot.image.deleted")
  end
end
