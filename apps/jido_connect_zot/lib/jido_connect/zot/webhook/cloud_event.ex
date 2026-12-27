defmodule Jido.Connect.Zot.Webhook.CloudEvent do
  @moduledoc false
  alias Jido.Connect.Error
  alias Jido.Connect.Webhook, as: CoreWebhook

  @attributes ~w(specversion id source type time)
  @max_body_bytes 4_194_304

  def decode(body, headers, opts) when is_binary(body) and byte_size(body) <= @max_body_bytes do
    with {:ok, payload} when is_map(payload) <- Jason.decode(body),
         {:ok, envelope} <- envelope(payload, headers),
         :ok <- validate(envelope),
         :ok <- source(envelope, Keyword.get(opts, :source, "zotregistry.dev")) do
      {:ok, envelope}
    else
      {:error, %Error.ProviderError{}} = error -> error
      _other -> invalid()
    end
  end

  def decode(_body, _headers, _opts), do: invalid()

  defp envelope(payload, headers) do
    content_type = CoreWebhook.header(headers, "content-type")

    case media_type(content_type) do
      "application/cloudevents+json" ->
        {:ok, Map.take(payload, @attributes ++ ["data"])}

      "application/json" ->
        attrs = Map.new(@attributes, &{&1, CoreWebhook.header(headers, "ce-" <> &1)})
        {:ok, Map.put(attrs, "data", payload)}

      _other ->
        invalid()
    end
  end

  defp media_type(value) when is_binary(value),
    do: value |> String.split(";", parts: 2) |> hd() |> String.trim() |> String.downcase()

  defp media_type(_value), do: nil

  defp validate(event) do
    if event["specversion"] == "1.0" and
         Enum.all?(~w(id source type), &(is_binary(event[&1]) and event[&1] != "")) and
         is_map(event["data"]) and valid_time?(event["time"]) do
      :ok
    else
      invalid()
    end
  end

  defp valid_time?(nil), do: true

  defp valid_time?(time) when is_binary(time),
    do: match?({:ok, _, _}, DateTime.from_iso8601(time))

  defp valid_time?(_time), do: false

  defp source(%{"source" => expected}, expected), do: :ok

  defp source(_event, _expected),
    do:
      {:error,
       Error.provider("Unexpected Zot event source", provider: :zot, reason: :unexpected_source)}

  def invalid do
    {:error,
     Error.provider("Invalid Zot CloudEvent payload", provider: :zot, reason: :invalid_payload)}
  end
end
