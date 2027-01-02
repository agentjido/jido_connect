defmodule Jido.Connect.Zot.WebhookTest do
  use ExUnit.Case, async: true
  alias Jido.Connect.{Error, WebhookDelivery}
  alias Jido.Connect.Zot
  alias Jido.Connect.Zot.Webhook

  @events ~w(repository.created image.updated image.deleted image.lint_failed image.scanned)
  @credentials {:bearer, "receiver-secret"}
  @data %{
    "name" => "team/app",
    "reference" => "latest",
    "digest" => "sha256:abc",
    "mediaType" => "application/vnd.oci.image.manifest.v1+json",
    "actor" => %{"name" => "robot"},
    "request" => %{"addr" => "127.0.0.1", "method" => "PUT", "useragent" => "docker"},
    "summary" => %{"count" => 3, "criticalCount" => 1, "maxSeverity" => "CRITICAL"}
  }

  defp headers(event \\ "image.updated") do
    %{
      "authorization" => "Bearer receiver-secret",
      "content-type" => "application/json",
      "ce-specversion" => "1.0",
      "ce-id" => "event-1",
      "ce-source" => "zotregistry.dev",
      "ce-type" => "zotregistry." <> event,
      "ce-time" => "2026-12-22T10:00:00Z"
    }
  end

  defp structured(event, data \\ @data) do
    Jason.encode!(%{
      specversion: "1.0",
      id: "event-1",
      source: "zotregistry.dev",
      type: "zotregistry." <> event,
      time: "2026-12-22T10:00:00Z",
      data: data
    })
  end

  test "discovers five metadata-only triggers whose handlers produce schema-valid signals" do
    triggers = Zot.integration().triggers
    assert Enum.sort(Enum.map(triggers, & &1.id)) == Enum.sort(Enum.map(@events, &("zot." <> &1)))

    for event <- @events do
      trigger = Enum.find(triggers, &(&1.id == "zot." <> event))
      assert trigger.kind == :webhook
      sensor = Module.concat([Zot, Sensors, Macro.camelize(to_string(trigger.name))])
      assert sensor.runtime_mode() == :metadata_only
      assert sensor.signal_type() == trigger.id
      assert trigger.host_policy_required?

      assert {:ok, delivery} =
               Webhook.verify_delivery(Jason.encode!(@data), headers(event), @credentials)

      assert {:ok, signal} = trigger.handler.normalize_signal(delivery)
      assert {:ok, _} = Zoi.parse(trigger.signal_schema, signal)
      assert signal.repository == "team/app"
      assert signal.event == "zot." <> event
    end
  end

  test "binary and structured CloudEvents produce the same signal" do
    assert {:ok, binary} = Webhook.verify_delivery(Jason.encode!(@data), headers(), @credentials)

    assert {:ok, structured} =
             Webhook.verify_delivery(
               structured("image.updated"),
               %{
                 "Authorization" => "Bearer receiver-secret",
                 "Content-Type" => "application/cloudevents+json; charset=utf-8"
               },
               @credentials
             )

    assert binary.normalized_signal |> Map.delete(:delivery) ==
             structured.normalized_signal |> Map.delete(:delivery)

    assert binary.signature_state == :verified
    assert binary.normalized_signal.actor == %{"name" => "robot"}
    assert binary.normalized_signal.request["method"] == "PUT"
    assert binary.normalized_signal.summary["count"] == 3
    assert binary.normalized_signal.summary["criticalCount"] == 1
  end

  test "authenticates Basic sinks, including passwords containing a colon" do
    credentials = {:basic, "sink", "pass:word"}
    h = Map.put(headers(), "authorization", "Basic " <> Base.encode64("sink:pass:word"))
    assert {:ok, delivery} = Webhook.verify_delivery(Jason.encode!(@data), h, credentials)
    refute Map.has_key?(delivery.headers, "authorization")

    refute Jason.encode!(WebhookDelivery.to_public_map(delivery)) =~
             Base.encode64("sink:pass:word")
  end

  test "fails closed for missing, wrong, malformed or unconfigured credentials" do
    for {h, credential} <- [
          {Map.delete(headers(), "authorization"), @credentials},
          {Map.put(headers(), "authorization", "Bearer wrong"), @credentials},
          {Map.put(headers(), "authorization", "Basic ???"), {:basic, "sink", "password"}},
          {headers(), nil},
          {headers(), {:bearer, ""}},
          {headers(), {:basic, "", ""}}
        ] do
      assert {:error, %Error.AuthError{}} = Webhook.verify_delivery("{invalid", h, credential)
    end
  end

  test "pins source and custom type namespace" do
    h =
      headers()
      |> Map.put("ce-source", "https://registry.example.com")
      |> Map.put("ce-type", "com.example.registry.image.updated")

    assert {:error, %{reason: :unexpected_source}} =
             Webhook.verify_delivery(Jason.encode!(@data), h, @credentials)

    assert {:ok, %{normalized_signal: %{event: "zot.image.updated"}}} =
             Webhook.verify_delivery(Jason.encode!(@data), h, @credentials,
               source: "https://registry.example.com",
               type_prefix: "com.example.registry"
             )

    assert {:ok, %{normalized_signal: nil}} =
             Webhook.verify_delivery(Jason.encode!(@data), headers(), @credentials,
               type_prefix: "com.example.registry"
             )
  end

  test "dedupes on source plus id, never id alone" do
    body = Jason.encode!(@data)
    assert {:ok, first} = Webhook.verify_delivery(body, headers(), @credentials)
    key = first.metadata.dedupe_key

    assert {:ok, %{duplicate?: true}} =
             Webhook.verify_delivery(body, headers(), @credentials, seen_delivery_ids: [key])

    h = Map.put(headers(), "ce-source", "another-registry")

    assert {:ok, %{duplicate?: false}} =
             Webhook.verify_delivery(body, h, @credentials,
               source: "another-registry",
               seen_delivery_ids: [key]
             )
  end

  test "preserves full routing identities and dedupe keys beyond sanitizer display limits" do
    source = "https://registry.example/" <> String.duplicate("tenant-", 90)
    id = String.duplicate("event-", 90)
    h = headers() |> Map.put("ce-source", source) |> Map.put("ce-id", id)

    assert {:ok, delivery} =
             Webhook.verify_delivery(Jason.encode!(@data), h, @credentials, source: source)

    assert delivery.normalized_signal.source == source
    assert delivery.normalized_signal.event_id == id
    assert delivery.normalized_signal.delivery.dedupe_key == delivery.metadata.dedupe_key
    assert Jason.decode!(delivery.metadata.dedupe_key) == [source, id]
  end

  test "does not keep credentials, raw manifests, arbitrary headers or extensions" do
    data =
      Map.merge(@data, %{
        "manifest" => ~s({"password":"embedded-secret"}),
        "api_key" => "data-secret"
      })
      |> put_in(["request", "authorization"], "request-secret")

    h = Map.put(headers(), "x-private", "header-secret")
    assert {:ok, delivery} = Webhook.verify_delivery(Jason.encode!(data), h, @credentials)
    public = Jason.encode!(WebhookDelivery.to_public_map(delivery))

    for secret <- ~w(receiver-secret embedded-secret data-secret request-secret header-secret) do
      refute public =~ secret
    end

    refute Map.has_key?(delivery.payload["data"], "manifest")
  end

  test "internal events work without actor or request and repository events need only a name" do
    assert {:ok, %{normalized_signal: signal}} =
             Webhook.verify_delivery(
               structured("repository.created", %{"name" => "team/app"}),
               Map.put(headers(), "content-type", "application/cloudevents+json"),
               @credentials
             )

    assert signal.repository == "team/app"
    refute Map.has_key?(signal, :actor)
    refute Map.has_key?(signal, :request)
  end

  test "unsupported types are verified without a signal and handlers reject mismatched events" do
    assert {:ok, %{normalized_signal: nil} = delivery} =
             Webhook.verify_delivery(Jason.encode!(@data), headers("unknown"), @credentials)

    assert {:error, %{reason: :unsupported_event}} = Webhook.normalize_signal(delivery)
    trigger = Enum.find(Zot.integration().triggers, &(&1.id == "zot.repository.created"))
    assert {:ok, image} = Webhook.verify_delivery(Jason.encode!(@data), headers(), @credentials)
    assert {:error, %{reason: :unsupported_event}} = trigger.handler.normalize_signal(image)
  end

  test "unknown event shapes do not require known Zot fields" do
    assert {:ok, %{normalized_signal: nil, payload: %{"data" => %{}}}} =
             Webhook.verify_delivery("{}", headers("future_event"), @credentials)
  end

  test "limits body size and validates structured envelopes independently of binary headers" do
    assert {:error, %{reason: :invalid_payload}} =
             Webhook.verify_delivery(String.duplicate("x", 4_194_305), headers(), @credentials)

    h = Map.put(headers(), "content-type", "application/cloudevents+json")

    for payload <- [
          %{},
          %{
            specversion: "0.3",
            id: "one",
            source: "zotregistry.dev",
            type: "zotregistry.image.updated",
            data: @data
          },
          %{
            specversion: "1.0",
            id: "one",
            source: "zotregistry.dev",
            type: "zotregistry.image.updated",
            data: []
          }
        ] do
      assert {:error, %{reason: :invalid_payload}} =
               Webhook.verify_delivery(Jason.encode!(payload), h, @credentials)
    end

    assert {:ok, %{normalized_signal: signal}} =
             Webhook.verify_delivery(
               Jason.encode!(@data),
               Map.delete(headers(), "ce-time"),
               @credentials
             )

    refute Map.has_key?(signal, :time)
  end

  test "rejects malformed envelopes and known-event data with safe errors" do
    for h <- [
          Map.delete(headers(), "ce-id"),
          Map.put(headers(), "ce-specversion", "0.3"),
          Map.put(headers(), "ce-time", "yesterday"),
          Map.put(headers(), "ce-source", ""),
          Map.put(headers(), "ce-type", "")
        ] do
      assert {:error, %Error.ProviderError{}} =
               Webhook.verify_delivery(Jason.encode!(@data), h, @credentials)
    end

    for body <- [
          "{secret-input",
          "[]",
          "null",
          Jason.encode!(%{"name" => 3}),
          structured("image.updated", [])
        ] do
      assert {:error, error} = Webhook.verify_delivery(body, headers(), @credentials)
      refute inspect(error) =~ "secret-input"
    end

    for bad <- [
          %{"name" => "app", "digest" => []},
          %{"name" => "app", "actor" => "bad"},
          %{"name" => "app", "summary" => %{"count" => "three"}}
        ] do
      assert {:error, _} =
               Webhook.verify_delivery(
                 structured("image.scanned", bad),
                 Map.put(headers(), "content-type", "application/cloudevents+json"),
                 @credentials
               )
    end
  end

  test "truncated multibyte text stays valid UTF-8 and JSON-encodable" do
    name = String.duplicate("a", 511) <> "é"
    data = Map.put(@data, "actor", %{"name" => name})

    assert {:ok, delivery} = Webhook.verify_delivery(Jason.encode!(data), headers(), @credentials)

    assert String.valid?(delivery.normalized_signal.actor["name"])
    assert {:ok, _} = Jason.encode(delivery.normalized_signal)
    assert {:ok, _} = Jason.encode(delivery.payload)
  end
end
