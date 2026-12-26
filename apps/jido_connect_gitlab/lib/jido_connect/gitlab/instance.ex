defmodule Jido.Connect.GitLab.Instance do
  @moduledoc false

  alias Jido.Connect.Error

  # glab selects a configured host. Do not silently discard a path or port.
  @spec glab_host(String.t()) :: String.t() | nil
  def glab_host(url) do
    case URI.parse(url) do
      %URI{host: host, port: 443, path: nil} when host != "gitlab.com" -> host
      _ -> nil
    end
  end

  @spec base_url!(String.t() | nil) :: String.t()
  def base_url!(override) do
    url = override || System.get_env("GITLAB_BASE_URL", "https://gitlab.com")

    case URI.new(url) do
      {:ok,
       %URI{scheme: "https", host: host, userinfo: nil, query: nil, fragment: nil, port: port}}
      when host not in [nil, ""] and port in 1..65_535 ->
        String.trim_trailing(url, "/")

      _ ->
        raise Error.config("Use an HTTPS GitLab base URL without credentials, query or fragment.",
                key: "GITLAB_BASE_URL"
              )
    end
  end
end
