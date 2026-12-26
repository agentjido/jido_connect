defmodule Jido.Connect.Confluence.Contract do
  @moduledoc false

  @maximum_identifier_length 255
  @maximum_title_length 255
  @maximum_markdown_length 100_000
  @maximum_cursor_length 2_048
  @maximum_version_message_length 255
  @default_limit 25
  @maximum_limit 250
  @default_max_characters 20_000
  @maximum_max_characters 100_000

  @spec maximum_identifier_length() :: pos_integer()
  def maximum_identifier_length, do: @maximum_identifier_length
  @spec maximum_title_length() :: pos_integer()
  def maximum_title_length, do: @maximum_title_length
  @spec maximum_markdown_length() :: pos_integer()
  def maximum_markdown_length, do: @maximum_markdown_length
  @spec maximum_cursor_length() :: pos_integer()
  def maximum_cursor_length, do: @maximum_cursor_length
  @spec maximum_version_message_length() :: pos_integer()
  def maximum_version_message_length, do: @maximum_version_message_length
  @spec default_limit() :: pos_integer()
  def default_limit, do: @default_limit
  @spec maximum_limit() :: pos_integer()
  def maximum_limit, do: @maximum_limit
  @spec default_max_characters() :: pos_integer()
  def default_max_characters, do: @default_max_characters
  @spec maximum_max_characters() :: pos_integer()
  def maximum_max_characters, do: @maximum_max_characters
end
