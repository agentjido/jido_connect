defmodule Jido.Connect.Slack.Client.Pins do
  @moduledoc "Slack pins API boundary."

  alias Jido.Connect.Slack.Client.{Params, Response, Transport}

  @doc "Calls Slack’s `pins.list` method."
  @spec list_pins(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_pins(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/pins.list", params: Params.pin_list_params(params))
    |> Response.handle_pin_list_response(params)
  end

  @doc "Runs the Slack `add_pin` operation with the supplied token."
  @spec add_pin(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def add_pin(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/pins.add", json: Params.pin_params(attrs))
    |> Response.handle_add_pin_response(attrs)
  end

  @doc "Calls Slack’s `pins.remove` method."
  @spec remove_pin(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def remove_pin(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/pins.remove", json: Params.pin_params(attrs))
    |> Response.handle_remove_pin_response(attrs)
  end
end
