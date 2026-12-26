defmodule Jido.Connect.Slack.Client.Identity do
  @moduledoc "Slack auth and team metadata API boundary."

  alias Jido.Connect.Slack.Client.{Params, Response, Transport}

  @doc "Calls Slack’s `auth.test` method."
  @spec auth_test(String.t()) :: {:ok, map()} | {:error, term()}
  def auth_test(access_token) when is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/auth.test")
    |> Response.handle_map_response()
  end

  @doc "Runs the Slack `team_info` operation with the supplied token."
  @spec team_info(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def team_info(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/team.info", params: Params.team_info_params(params))
    |> Response.handle_team_info_response()
  end
end
