defmodule Jido.Connect.Zot.Webhook.Verification do
  @moduledoc false
  alias Jido.Connect.{Error, Security, WebhookDelivery}
  alias Jido.Connect.Webhook, as: CoreWebhook
  alias Jido.Connect.Zot.Webhook.{CloudEvent, Normalizer}

  def verify_delivery(body, headers, credentials, opts \\ []) do
    with :ok <- authenticate(headers, credentials),
         {:ok, envelope} <- CloudEvent.decode(body, headers, opts),
         event =
           Normalizer.event(envelope["type"], Keyword.get(opts, :type_prefix, "zotregistry")),
         {:ok, data} <- Normalizer.data(envelope["data"], event) do
      key = Jason.encode!([envelope["source"], envelope["id"]])
      # Keep the original type in the safe envelope, and the canonical Connect
      # type on delivery.event so hosts can route independent of registry prefix.
      delivery =
        WebhookDelivery.verified!(:zot, %{
          delivery_id: envelope["id"],
          source: envelope["source"],
          event: event,
          payload: Map.put(envelope, "data", data),
          headers: %{},
          duplicate?: CoreWebhook.duplicate?(key, Keyword.get(opts, :seen_delivery_ids, [])),
          metadata: %{dedupe_key: key, cloud_event_type: envelope["type"]}
        })

      case Normalizer.normalize_signal(delivery) do
        {:ok, signal} -> {:ok, WebhookDelivery.put_signal(delivery, signal)}
        {:error, _error} -> {:ok, delivery}
      end
    end
  end

  def authenticate(headers, credentials) when is_map(headers) do
    with {:ok, expected} <- expected_authorization(credentials),
         actual when is_binary(actual) <- CoreWebhook.header(headers, "authorization"),
         true <- Security.secure_compare?(actual, expected) do
      :ok
    else
      _other -> invalid_auth()
    end
  end

  def authenticate(_headers, _credentials), do: invalid_auth()

  defp expected_authorization({:basic, username, password})
       when is_binary(username) and username != "" and is_binary(password) and password != "" do
    if String.contains?(username, ":"),
      do: :error,
      else: {:ok, "Basic " <> Base.encode64(username <> ":" <> password)}
  end

  defp expected_authorization({:bearer, token}) when is_binary(token) and token != "",
    do: {:ok, "Bearer " <> token}

  defp expected_authorization(_credentials), do: :error

  defp invalid_auth,
    do:
      {:error,
       Error.auth("Zot webhook authentication failed", reason: :invalid_webhook_credentials)}
end
