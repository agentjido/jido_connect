defmodule Jido.Connect.Calcom.Client.Response do
  @moduledoc "Cal.com response handling."

  alias Jido.Connect.Calcom.Client.Transport
  alias Jido.Connect.Calcom.Normalizer
  alias Jido.Connect.Data

  @doc "Normalizes the event types response and reports Cal.com API errors."
  @spec handle_event_types_response(term()) :: {:ok, [map()] | map()} | {:error, term()}
  def handle_event_types_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.event_types/1, "Cal.com event types response was invalid")
  end

  def handle_event_types_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com event types response was invalid", body)
  end

  def handle_event_types_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the list bookings response and reports Cal.com API errors."
  @spec handle_list_bookings_response(term()) :: {:ok, [map()] | map()} | {:error, term()}
  def handle_list_bookings_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.bookings/1, "Cal.com bookings response was invalid")
  end

  def handle_list_bookings_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com bookings response was invalid", body)
  end

  def handle_list_bookings_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the get booking response and reports Cal.com API errors."
  @spec handle_get_booking_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_get_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      fn b -> Normalizer.booking(Data.get(b, "data", b)) end,
      "Cal.com booking response was invalid"
    )
  end

  def handle_get_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com booking response was invalid", body)
  end

  def handle_get_booking_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the cancel booking response and reports Cal.com API errors."
  @spec handle_cancel_booking_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_cancel_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      fn b -> Normalizer.booking(Data.get(b, "data", b)) end,
      "Cal.com cancel booking response was invalid"
    )
  end

  def handle_cancel_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com cancel booking response was invalid", body)
  end

  def handle_cancel_booking_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the reschedule booking response and reports Cal.com API errors."
  @spec handle_reschedule_booking_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_reschedule_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      fn b -> Normalizer.booking(Data.get(b, "data", b)) end,
      "Cal.com reschedule booking response was invalid"
    )
  end

  def handle_reschedule_booking_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com reschedule booking response was invalid", body)
  end

  def handle_reschedule_booking_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the create webhook response and reports Cal.com API errors."
  @spec handle_create_webhook_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_create_webhook_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      fn b -> Normalizer.webhook(Data.get(b, "data", b)) end,
      "Cal.com create webhook response was invalid"
    )
  end

  def handle_create_webhook_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com create webhook response was invalid", body)
  end

  def handle_create_webhook_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the list webhooks response and reports Cal.com API errors."
  @spec handle_list_webhooks_response(term()) :: {:ok, [map()] | map()} | {:error, term()}
  def handle_list_webhooks_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(body, &Normalizer.webhooks/1, "Cal.com webhooks response was invalid")
  end

  def handle_list_webhooks_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com webhooks response was invalid", body)
  end

  def handle_list_webhooks_response(response), do: Transport.handle_error_response(response)

  @doc "Normalizes the delete webhook response and reports Cal.com API errors."
  @spec handle_delete_webhook_response(term()) :: {:ok, map()} | {:error, term()}
  def handle_delete_webhook_response({:ok, %{status: status, body: body}})
      when status in 200..299 and is_map(body) do
    normalize_one(
      body,
      fn b -> Normalizer.webhook(Data.get(b, "data", b)) end,
      "Cal.com delete webhook response was invalid"
    )
  end

  def handle_delete_webhook_response({:ok, %{status: status, body: body}})
      when status in 200..299 do
    Transport.invalid_success_response("Cal.com delete webhook response was invalid", body)
  end

  def handle_delete_webhook_response(response), do: Transport.handle_error_response(response)

  defp normalize_one(body, normalizer, message) do
    case normalizer.(body) do
      {:ok, item} -> {:ok, item}
      {:error, _error} -> Transport.invalid_success_response(message, body)
    end
  end
end
