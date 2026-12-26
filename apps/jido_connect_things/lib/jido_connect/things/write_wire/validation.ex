defmodule Jido.Connect.Things.WriteWire.Validation do
  @moduledoc false

  alias Jido.Connect.Error
  alias Jido.Connect.Things.Identifier

  @spec title(term()) :: {:ok, String.t()} | {:error, term()}
  def title(value), do: text(value, :title, 1, 2_000, false)
  @spec notes(term()) :: {:ok, String.t()} | {:error, term()}
  def notes(value), do: text(value, :notes, 0, 10_000, true)

  @spec identifier(term()) :: {:ok, String.t()} | {:error, term()}
  def identifier(value) do
    case Identifier.validate(value) do
      :ok -> {:ok, value}
      {:error, reason} -> validation_error(:id, :unsafe_identifier, %{identifier_reason: reason})
    end
  end

  @spec timestamp(term()) :: {:ok, float()} | {:error, term()}
  def timestamp(%DateTime{} = datetime) do
    {:ok, DateTime.to_unix(datetime, :microsecond) / 1_000_000}
  end

  def timestamp(value) when is_integer(value) and value > 0, do: {:ok, value * 1.0}

  def timestamp(value) when is_float(value) and value > 0 do
    case Jason.encode(value) do
      {:ok, _encoded} -> {:ok, value}
      {:error, _error} -> validation_error(:timestamp, :not_finite)
    end
  end

  def timestamp(_value), do: validation_error(:timestamp, :invalid_timestamp)

  @spec nullable_date(term()) :: {:ok, number() | nil} | {:error, term()}
  def nullable_date(nil), do: {:ok, nil}

  def nullable_date(%Date{} = value), do: day_timestamp(value)

  def nullable_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> day_timestamp(date)
      {:error, _reason} -> validation_error(:date, :invalid_date)
    end
  end

  def nullable_date(_value), do: validation_error(:date, :invalid_date)

  @spec identifiers(term(), atom(), pos_integer()) :: {:ok, [String.t()]} | {:error, term()}
  def identifiers(values, field, maximum \\ 100)

  def identifiers(values, field, maximum)
      when is_list(values) and length(values) <= maximum do
    if Enum.uniq(values) == values do
      Enum.reduce_while(values, {:ok, []}, fn value, {:ok, ids} ->
        collect_id(value, ids, field)
      end)
    else
      validation_error(field, :duplicate_identifier)
    end
  end

  def identifiers(values, field, maximum) when is_list(values),
    do: validation_error(field, :too_many, %{maximum: maximum})

  def identifiers(_values, field, _maximum), do: validation_error(field, :must_be_list)

  @spec changes(map()) :: {:ok, keyword()} | {:error, term()}
  def changes(input) when is_map(input) do
    attrs =
      [
        :title,
        :notes,
        :schedule,
        :deadline,
        :tag_ids,
        :area_ids,
        :project_ids,
        :heading_ids,
        :status,
        :stopped_at,
        :in_trash
      ]
      |> Enum.reduce([], fn key, acc ->
        if Map.has_key?(input, key), do: [{key, Map.get(input, key)} | acc], else: acc
      end)
      |> Enum.reverse()

    if attrs == [] do
      validation_error(:changes, :no_changes)
    else
      {:ok, attrs}
    end
  end

  defp day_timestamp(date) do
    case DateTime.new(date, ~T[00:00:00], "Etc/UTC") do
      {:ok, datetime} -> timestamp(datetime)
      {:error, _reason} -> validation_error(:date, :invalid_date)
    end
  end

  defp text(value, field, minimum, maximum, multiline?) when is_binary(value) do
    length = String.length(value)

    cond do
      not String.valid?(value) ->
        validation_error(field, :invalid_utf8)

      String.contains?(value, "\0") ->
        validation_error(field, :contains_nul)

      not multiline? and String.contains?(value, ["\r", "\n"]) ->
        validation_error(field, :contains_newline)

      length < minimum ->
        validation_error(field, :too_short, %{minimum: minimum})

      length > maximum ->
        validation_error(field, :too_long, %{maximum: maximum})

      true ->
        {:ok, value}
    end
  end

  defp text(_value, field, _minimum, _maximum, _multiline?),
    do: validation_error(field, :must_be_string)

  defp validation_error(field, reason, details \\ %{}) do
    {:error,
     Error.validation("Things action input is invalid",
       reason: reason,
       subject: field,
       details: Map.put(details, :field, field)
     )}
  end

  defp collect_id(value, ids, field) do
    case identifier(value) do
      {:ok, id} -> {:cont, {:ok, ids ++ [id]}}
      {:error, _error} -> {:halt, validation_error(field, :unsafe_identifier)}
    end
  end
end
