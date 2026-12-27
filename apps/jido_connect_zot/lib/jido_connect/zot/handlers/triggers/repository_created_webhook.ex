defmodule Jido.Connect.Zot.Handlers.Triggers.RepositoryCreatedWebhook do
  @moduledoc false
  def normalize_signal(delivery) do
    Jido.Connect.Zot.Webhook.Normalizer.normalize_signal(delivery, "zot.repository.created")
  end
end
