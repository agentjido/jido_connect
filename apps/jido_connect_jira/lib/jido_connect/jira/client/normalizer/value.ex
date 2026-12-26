defmodule Jido.Connect.Jira.Client.Normalizer.Value do
  @moduledoc false

  alias Jido.Connect.Data

  @spec get(map(), atom()) :: term()
  def get(map, key), do: Data.get(map, key)

  @spec id(term()) :: {:ok, String.t()} | :error
  def id(value) when is_integer(value) and value > 0, do: {:ok, Integer.to_string(value)}

  def id(value) when is_binary(value) do
    case Integer.parse(value) do
      {integer, ""} when integer > 0 -> {:ok, Integer.to_string(integer)}
      _other -> :error
    end
  end

  def id(_value), do: :error

  @spec required_string(term()) :: {:ok, String.t()} | :error
  def required_string(value) when is_binary(value) and value != "", do: {:ok, value}
  def required_string(_value), do: :error

  @spec optional_string(term()) :: {:ok, String.t() | nil} | :error
  def optional_string(nil), do: {:ok, nil}
  def optional_string(value), do: required_string(value)

  @spec optional_map(term()) :: {:ok, map() | nil} | :error
  def optional_map(nil), do: {:ok, nil}
  def optional_map(value) when is_map(value), do: {:ok, value}
  def optional_map(_value), do: :error

  @spec optional_map_list(term()) :: {:ok, [map()]} | :error
  def optional_map_list(nil), do: {:ok, []}

  def optional_map_list(value) when is_list(value) do
    if Enum.all?(value, &is_map/1), do: {:ok, value}, else: :error
  end

  def optional_map_list(_value), do: :error

  @spec boolean(term()) :: {:ok, boolean()} | :error
  def boolean(value) when is_boolean(value), do: {:ok, value}
  def boolean(_value), do: :error

  @spec optional_boolean(term()) :: {:ok, boolean() | nil} | :error
  def optional_boolean(nil), do: {:ok, nil}
  def optional_boolean(value), do: boolean(value)

  @spec non_negative(term()) :: {:ok, non_neg_integer()} | :error
  def non_negative(value) when is_integer(value) and value >= 0, do: {:ok, value}
  def non_negative(_value), do: :error

  @spec optional_non_negative(term()) :: {:ok, non_neg_integer() | nil} | :error
  def optional_non_negative(nil), do: {:ok, nil}
  def optional_non_negative(value), do: non_negative(value)

  @spec positive(term()) :: {:ok, pos_integer()} | :error
  def positive(value) when is_integer(value) and value > 0, do: {:ok, value}
  def positive(_value), do: :error

  @spec optional_cursor(term()) :: {:ok, String.t() | nil} | :error
  def optional_cursor(nil), do: {:ok, nil}
  def optional_cursor(""), do: {:ok, nil}
  def optional_cursor(value), do: required_string(value)

  @spec https_url(term()) :: {:ok, String.t()} | :error
  def https_url(value) when is_binary(value) do
    uri = URI.parse(value)

    if uri.scheme == "https" and is_binary(uri.host) and uri.host != "" and is_nil(uri.userinfo),
      do: {:ok, value},
      else: :error
  end

  def https_url(_value), do: :error
end
