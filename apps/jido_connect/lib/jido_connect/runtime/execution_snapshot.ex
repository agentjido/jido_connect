defmodule Jido.Connect.ExecutionSnapshot do
  @moduledoc false

  alias Jido.Connect.{ActionSpec, Callback, Connection, CredentialLease, Error, Sanitizer}

  @reserved_preview_keys ["action_id", "connection", "input_fields"]

  @spec hash(term()) :: String.t()
  def hash(value) do
    value
    |> :erlang.term_to_binary([:deterministic])
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
  end

  @spec action_hash(ActionSpec.t()) :: String.t()
  def action_hash(%ActionSpec{} = action) do
    action
    |> Map.from_struct()
    |> hash()
  end

  @spec connection_hash(Connection.t()) :: String.t()
  def connection_hash(%Connection{} = connection) do
    connection
    |> Map.from_struct()
    |> hash()
  end

  @spec lease_hash(CredentialLease.t()) :: {:ok, String.t()} | {:error, Error.error()}
  def lease_hash(%CredentialLease{} = lease) do
    public = CredentialLease.to_public_map(lease)

    case Application.fetch_env(:jido_connect, :lease_hmac_key) do
      :error ->
        {:ok, hash(public)}

      {:ok, key} when is_binary(key) and byte_size(key) >= 32 ->
        data =
          :erlang.term_to_binary({:jido_connect_lease_v1, public, lease.fields}, [:deterministic])

        mac = :crypto.mac(:hmac, :sha256, key, data)
        {:ok, Base.encode16(mac, case: :lower)}

      {:ok, _invalid} ->
        {:error,
         Error.validation("Lease HMAC key must be a binary of at least 32 bytes",
           reason: :invalid_lease_hmac_key,
           subject: :lease_hmac_key
         )}
    end
  end

  @spec preview(ActionSpec.t(), map(), Connection.t()) ::
          {:ok, map()} | {:error, Error.error()}
  def preview(%ActionSpec{} = action, input, %Connection{} = connection) do
    base = %{
      action_id: action.id,
      connection: %{
        id: connection.id,
        provider: connection.provider,
        profile: connection.profile,
        subject: Sanitizer.sanitize(connection.subject, :transport)
      },
      input_fields: input |> Map.keys() |> Enum.map(&field_name/1) |> Enum.sort()
    }

    case action.preview do
      nil ->
        {:ok, base}

      module ->
        with {:ok, result} <-
               Callback.call(module, :preview, [input, base],
                 phase: :preview,
                 details: %{operation_id: action.id}
               ),
             {:ok, provider_preview} <- normalize_preview(result, action.id) do
          provider_preview =
            provider_preview
            |> Sanitizer.sanitize(:transport)
            |> Map.new()
            |> Map.drop(@reserved_preview_keys)

          {:ok, Map.merge(provider_preview, base)}
        end
    end
  end

  defp normalize_preview({:ok, preview}, action_id), do: normalize_preview(preview, action_id)
  defp normalize_preview(preview, _action_id) when is_map(preview), do: {:ok, preview}

  defp normalize_preview({:error, %_module{} = error}, action_id) do
    if Error.error?(error),
      do: {:error, error},
      else: {:error, preview_error(error, action_id)}
  end

  defp normalize_preview({:error, reason}, action_id),
    do: {:error, preview_error(reason, action_id)}

  defp normalize_preview(result, action_id),
    do: {:error, preview_error({:invalid_result, result}, action_id)}

  defp preview_error(reason, action_id) do
    Error.execution("Provider preview failed",
      phase: :preview,
      details: %{
        operation_id: action_id,
        error: Sanitizer.sanitize(reason, :transport)
      }
    )
  end

  defp field_name(field) when is_atom(field), do: Atom.to_string(field)
  defp field_name(field) when is_binary(field), do: field
  defp field_name(_field), do: "unknown"
end
