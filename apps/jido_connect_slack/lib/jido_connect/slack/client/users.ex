defmodule Jido.Connect.Slack.Client.Users do
  @moduledoc "Slack users API boundary."

  alias Jido.Connect.Slack.Client.{Params, Response, Transport}

  @doc "Calls Slack’s `users.list` method."
  @spec list_users(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_users(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/users.list", params: Params.list_users_params(params))
    |> Response.handle_user_list_response()
  end

  @doc "Runs the Slack `user_info` operation with the supplied token."
  @spec user_info(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def user_info(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/users.info", params: Params.user_info_params(params))
    |> Response.handle_user_info_response()
  end

  @doc "Calls Slack’s `users.lookupByEmail` method."
  @spec lookup_user_by_email(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def lookup_user_by_email(params, access_token)
      when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/users.lookupByEmail", params: Params.lookup_user_by_email_params(params))
    |> Response.handle_lookup_user_by_email_response()
  end
end
