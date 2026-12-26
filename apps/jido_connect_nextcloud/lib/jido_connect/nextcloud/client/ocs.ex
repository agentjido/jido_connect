defmodule Jido.Connect.Nextcloud.Client.OCS do
  @moduledoc "Nextcloud OCS API client."

  alias Jido.Connect.Nextcloud.Client.Transport

  @share_base "/ocs/v2.php/apps/files_sharing/api/v1"
  @sharee_base "/ocs/v1.php/apps/files_sharing/api/v1"

  @doc "Fetches server capabilities."
  @spec capabilities(map()) :: {:ok, Req.Response.t()} | {:error, Exception.t()}
  def capabilities(credentials) do
    credentials
    |> ocs_request()
    |> Transport.request(:get, url: "/ocs/v2.php/cloud/capabilities")
  end

  @doc "Lists shares matching the supplied filters."
  @spec list_shares(map(), map()) :: {:ok, Req.Response.t()} | {:error, Exception.t()}
  def list_shares(credentials, params \\ %{}) do
    credentials
    |> ocs_request()
    |> Transport.request(:get, url: "#{@share_base}/shares", params: clean_params(params))
  end

  @doc "Fetches a share by ID."
  @spec get_share(map(), String.t() | integer()) ::
          {:ok, Req.Response.t()} | {:error, Exception.t()}
  def get_share(credentials, share_id) do
    credentials
    |> ocs_request()
    |> Transport.request(:get, url: "#{@share_base}/shares/#{share_id}")
  end

  @doc "Creates a share for a file or folder."
  @spec create_share(map(), map()) :: {:ok, Req.Response.t()} | {:error, Exception.t()}
  def create_share(credentials, params) do
    credentials
    |> ocs_request()
    |> Transport.request(:post, url: "#{@share_base}/shares", form: clean_params(params))
  end

  @doc "Changes the options of a share."
  @spec update_share(map(), String.t() | integer(), map()) ::
          {:ok, Req.Response.t()} | {:error, Exception.t()}
  def update_share(credentials, share_id, params) do
    credentials
    |> ocs_request()
    |> Transport.request(:put,
      url: "#{@share_base}/shares/#{share_id}",
      form: clean_params(params)
    )
  end

  @doc "Removes a share by ID."
  @spec delete_share(map(), String.t() | integer()) ::
          {:ok, Req.Response.t()} | {:error, Exception.t()}
  def delete_share(credentials, share_id) do
    credentials
    |> ocs_request()
    |> Transport.request(:delete, url: "#{@share_base}/shares/#{share_id}")
  end

  @doc "Searches for users and groups that can receive a share."
  @spec search_sharees(map(), map()) :: {:ok, Req.Response.t()} | {:error, Exception.t()}
  def search_sharees(credentials, params) do
    credentials
    |> ocs_request()
    |> Transport.request(:get, url: "#{@sharee_base}/sharees", params: clean_params(params))
  end

  @doc "Requests an Office launch token for a file."
  @spec office_launch_token(map(), String.t() | integer(), String.t(), String.t()) ::
          {:ok, Req.Response.t()} | {:error, Exception.t()}
  def office_launch_token(credentials, file_id, app_id, app_secret) do
    credentials
    |> ocs_request()
    |> Transport.request(:get,
      url: "/index.php/apps/richdocuments/wopi/extapp/data/#{file_id}",
      params: %{app_id: app_id, app_secret: app_secret}
    )
  end

  defp ocs_request(credentials) do
    Transport.request(credentials,
      accept: "application/json",
      headers: [
        {"ocs-apirequest", "true"},
        {"content-type", "application/x-www-form-urlencoded"}
      ]
    )
  end

  defp clean_params(params) do
    params
    |> Enum.reject(fn {_key, value} -> value in [nil, ""] end)
    |> Map.new(fn {key, value} -> {key, normalize_value(value)} end)
  end

  defp normalize_value(true), do: "true"
  defp normalize_value(false), do: "false"
  defp normalize_value(value), do: value
end
