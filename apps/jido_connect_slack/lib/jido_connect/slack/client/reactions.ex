defmodule Jido.Connect.Slack.Client.Reactions do
  @moduledoc "Slack reactions API boundary."

  alias Jido.Connect.Slack.Client.{Params, Response, Transport}

  @doc "Calls Slack’s `reactions.add` method."
  @spec add_reaction(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def add_reaction(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/reactions.add", json: Params.reaction_params(attrs))
    |> Response.handle_add_reaction_response(attrs)
  end

  @doc "Runs the Slack `remove_reaction` operation with the supplied token."
  @spec remove_reaction(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def remove_reaction(attrs, access_token) when is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/reactions.remove", json: Params.reaction_params(attrs))
    |> Response.handle_remove_reaction_response(attrs)
  end

  @doc "Calls Slack’s `reactions.get` method."
  @spec get_reactions(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_reactions(params, access_token) when is_map(params) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(url: "/reactions.get", params: Params.get_reactions_params(params))
    |> Response.handle_get_reactions_response(params)
  end
end
