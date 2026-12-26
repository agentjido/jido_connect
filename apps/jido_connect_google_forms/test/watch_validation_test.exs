defmodule Jido.Connect.Google.Forms.WatchValidationTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Forms.Client.Response
  alias Jido.Connect.Google.Forms.Handlers.Actions
  alias Jido.Connect.Google.Forms.Webhook
  alias Jido.Connect.WebhookDelivery

  test "rejects invalid watch identifiers and event types before dispatch" do
    ctx = %{credentials: %{}}

    for id <- [nil, 52, "  "] do
      assert {:error, %{reason: :invalid_forms_watch}} =
               Actions.CreateWatch.run(%{form_id: id}, ctx)

      assert {:error, %{reason: :invalid_forms_watch}} =
               Actions.RenewWatch.run(%{form_id: id}, ctx)

      assert {:error, %{reason: :invalid_forms_watch}} =
               Actions.RenewWatch.run(%{form_id: "f", watch_id: id}, ctx)
    end

    assert {:error, %{reason: :invalid_forms_watch}} =
             Actions.CreateWatch.run(%{form_id: "f", event_type: "unknown"}, ctx)
  end

  test "rejects malformed Pub/Sub envelopes and invalid data" do
    assert {:error, %{reason: :invalid_pubsub_payload}} = Webhook.normalize_pubsub_push(%{})

    for data <- [nil, "!", Base.encode64("bad"), Base.encode64("[]"), Base.encode64("{}")] do
      assert {:error, %{reason: :invalid_pubsub_data}} =
               Webhook.normalize_pubsub_push(%{"message" => %{"data" => data}})
    end
  end

  def delete_watch(input, "token"), do: {:ok, input.watch_id}
  def create_watch(input, "token"), do: {:ok, input}
  def renew_watch(input, "token"), do: {:ok, input}

  test "dispatches valid watch requests with the configured token" do
    ctx = %{credentials: %{google_forms_client: __MODULE__, access_token: "token"}}
    input = %{form_id: "f", watch_id: "w", event_type: "SCHEMA_RESPONSES"}
    assert {:ok, %{watch: ^input}} = Actions.CreateWatch.run(input, ctx)
    assert {:ok, %{watch: ^input}} = Actions.RenewWatch.run(input, ctx)
    assert {:ok, %{result: "w"}} = Actions.DeleteWatch.run(input, ctx)

    for field <- [:form_id, :watch_id], value <- [nil, " "] do
      assert {:error, %{reason: :invalid_forms_watch}} =
               Actions.DeleteWatch.run(Map.put(input, field, value), ctx)
    end
  end

  test "rejects malformed batches without a client" do
    for requests <- [nil, [], [42], [%{}], List.duplicate(%{}, 1001)] do
      assert {:error, _} = Actions.BatchUpdateForm.run(%{requests: requests}, %{credentials: %{}})
    end
  end

  test "retains delivery metadata for Pub/Sub notifications" do
    data = Base.url_encode64(Jason.encode!(%{"formId" => "f", "id" => "w"}), padding: false)
    payload = %{"message" => %{"data" => data}}

    delivery = %WebhookDelivery{
      provider: :google_forms,
      delivery_id: "1",
      received_at: ~U[2026-01-01 00:00:00Z],
      payload: payload
    }

    assert {:ok, %{form_id: "f", watch_id: "w", delivery: %{id: "1", provider: :google_forms}}} =
             Webhook.normalize_signal(delivery)

    assert {:ok, %{form_id: "f", watch_id: "w"}} = Webhook.normalize_signal(payload)
  end

  test "rejects invalid response lists" do
    for entries <- [42, [42], [%{"responseId" => 42}]] do
      assert {:error, _} =
               Response.handle_response_list_response(
                 {:ok, %{status: 200, body: %{"responses" => entries}}}
               )
    end
  end
end
