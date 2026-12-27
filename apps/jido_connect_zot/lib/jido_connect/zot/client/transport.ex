defmodule Jido.Connect.Zot.Client.Transport do
  @moduledoc false
  alias Jido.Connect.{CredentialLease, Data, Error, ProviderResponse, Provider.Transport}

  def request(runtime, method, path, opts \\ []) do
    with :ok <- unexpired(runtime),
         {:ok, base_url, username, api_key} <- credentials(runtime) do
      {max_body, opts} = Keyword.pop(opts, :max_body, 4_194_304)
      req_options = Application.get_env(:jido_connect_zot, :req_options, [])
      request = Transport.basic_request(base_url, username, api_key, req_options: req_options)

      options = [
        url: path,
        method: method,
        redirect: false,
        retry: false,
        decode_body: false,
        receive_timeout: Map.get(runtime, :request_timeout_ms) || 30_000,
        into: capture(max_body)
      ]

      case Req.request(request, Keyword.merge(opts, options)) do
        {:ok, %{private: %{zot_body_too_large: true}}} -> invalid_response()
        {:ok, response} -> {:ok, response}
        {:error, _cause} = error -> failure(error, method)
      end
    end
  end

  defp capture(limit) do
    fn {:data, data}, {request, response} ->
      body = response.body || ""

      if byte_size(body) + byte_size(data) > limit do
        {:halt,
         {request, Req.Response.put_private(%{response | body: ""}, :zot_body_too_large, true)}}
      else
        {:cont, {request, %{response | body: body <> data}}}
      end
    end
  end

  def unexpired(%{credential_lease: %CredentialLease{} = lease}),
    do: CredentialLease.require_unexpired(lease)

  def unexpired(_), do: {:error, Error.auth("Zot credential lease is required")}

  def credentials(%{credentials: fields}) when is_map(fields) do
    base_url = Data.get(fields, :base_url)
    username = Data.get(fields, :username)
    api_key = Data.get(fields, :api_key)

    with true <- is_binary(base_url) and is_binary(username) and is_binary(api_key),
         true <- username != "" and api_key != "" and not String.contains?(username, ":"),
         %URI{scheme: "https", host: host, userinfo: nil, query: nil, fragment: nil, path: path} <-
           URI.parse(base_url),
         true <- is_binary(host) and host != "" and path in [nil, "", "/"] do
      {:ok, String.trim_trailing(base_url, "/"), username, api_key}
    else
      _ ->
        {:error,
         Error.auth("Zot requires an HTTPS registry origin, username, and API key",
           reason: :invalid_credentials
         )}
    end
  end

  def credentials(_), do: {:error, Error.auth("Zot credentials are required")}

  def expect({:ok, %{status: status} = response}, statuses, method) do
    if status in statuses, do: {:ok, response}, else: failure({:ok, response}, method)
  end

  def expect({:error, _} = error, _statuses, _method), do: error

  def json(%{body: body}) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, value} when is_map(value) -> {:ok, value}
      _ -> invalid_response()
    end
  end

  def json(_), do: invalid_response()

  def invalid_response,
    do:
      {:error, Error.provider("Invalid Zot response", provider: :zot, reason: :invalid_response)}

  # Delivery and retry hints come from the shared ProviderResponse rules, while
  # the error itself keeps only a summarized cause, never the raw adapter reason.
  def failure(result, method) do
    mutation? = method in [:post, :put, :patch, :delete]
    action_risk = if mutation?, do: :external_write, else: :read

    response =
      ProviderResponse.from_result!(:zot, result, action_risk: action_risk, mutation?: mutation?)

    {status, cause} =
      case result do
        {:ok, %{status: status}} -> {status, nil}
        {:error, cause} -> {nil, summarize_cause(cause)}
      end

    message =
      if is_nil(cause),
        do: "Zot API request failed",
        else: "Zot API request failed (#{cause.reason})"

    details =
      %{cause: cause, retry_after: response.retry_after}
      |> Map.reject(fn {_key, value} -> is_nil(value) end)

    {:error,
     Error.provider(message,
       details: details,
       provider: :zot,
       reason: if(is_nil(status), do: :request_error, else: :http_error),
       status: status,
       mutation?: mutation?,
       action_risk: action_risk,
       delivery: response.delivery
     )}
  end

  # Adapter exception messages and tuple payloads can contain URLs, headers, or
  # credential material. Keep the exception type and machine-readable code only.
  defp summarize_cause(%{__struct__: type} = exception) do
    %{type: type, reason: reason_code(Map.get(exception, :reason))}
  end

  defp summarize_cause(reason), do: %{reason: reason_code(reason)}

  defp reason_code(reason) when is_atom(reason) and reason not in [nil, true, false], do: reason
  defp reason_code({reason, _}) when is_atom(reason), do: reason
  defp reason_code(_), do: :unknown
end
