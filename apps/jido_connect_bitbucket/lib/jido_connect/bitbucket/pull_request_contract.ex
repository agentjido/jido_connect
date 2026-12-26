defmodule Jido.Connect.Bitbucket.PullRequestContract do
  @moduledoc false

  @slug_source "[A-Za-z0-9._-]+"
  @slug_pattern "^" <> @slug_source <> "$"
  @slug_regex Regex.compile!("\\A" <> @slug_source <> "\\z")
  @states ["open", "merged", "declined", "superseded"]
  @default_state "open"
  @default_limit 20
  @minimum_limit 1
  @maximum_limit 50
  @default_page 1
  @maximum_page 10_000

  @spec slug_pattern() :: String.t()
  def slug_pattern, do: @slug_pattern

  @spec slug_regex() :: Regex.t()
  def slug_regex, do: @slug_regex

  @spec states() :: [String.t()]
  def states, do: @states

  @spec response_states() :: [String.t()]
  def response_states, do: Enum.map(@states, &String.upcase/1)

  @spec default_state() :: String.t()
  def default_state, do: @default_state

  @spec default_limit() :: pos_integer()
  def default_limit, do: @default_limit

  @spec minimum_limit() :: pos_integer()
  def minimum_limit, do: @minimum_limit

  @spec maximum_limit() :: pos_integer()
  def maximum_limit, do: @maximum_limit

  @spec default_page() :: pos_integer()
  def default_page, do: @default_page

  @spec maximum_page() :: pos_integer()
  def maximum_page, do: @maximum_page
end
