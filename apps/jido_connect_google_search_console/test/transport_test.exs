defmodule Jido.Connect.Google.SearchConsole.TransportTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Google.SearchConsole.Client
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_google, :google_req_options)

    Application.put_env(:jido_connect_google, :google_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_google, :google_req_options, opts)
        :error -> Application.delete_env(:jido_connect_google, :google_req_options)
      end
    end)
  end

  @input %{
    site_url: "sc-domain:example.org",
    inspection_url: "https://example.org",
    sitemap_path: "sitemap.xml",
    fields: "items",
    body: %{}
  }
  @routes [
    {:list_sites, "GET", "/webmasters/v3/sites"},
    {:add_site, "PUT", "/webmasters/v3/sites/sc-domain%3Aexample.org"},
    {:list_sitemaps, "GET", "/webmasters/v3/sites/sc-domain%3Aexample.org/sitemaps"},
    {:submit_sitemap, "PUT", "/webmasters/v3/sites/sc-domain%3Aexample.org/sitemaps/sitemap.xml"},
    {:query_search_analytics, "POST",
     "/webmasters/v3/sites/sc-domain%3Aexample.org/searchAnalytics/query"},
    {:inspect_url, "POST", "/v1/urlInspection/index:inspect"}
  ]

  for {operation, method, path} <- @routes do
    test "#{operation} authenticates and normalizes its result" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert conn.method == unquote(method)
        assert conn.request_path == unquote(path)
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        site = %{"siteUrl" => @input.site_url, "permissionLevel" => "siteOwner"}

        Req.Test.json(
          conn,
          Map.merge(site, %{
            "siteEntry" => [site],
            "sitemap" => [%{"path" => "sitemap.xml"}],
            "inspectionResult" => %{"inspectionResultLink" => "https://example.org"},
            "rows" => []
          })
        )
      end)

      assert {:ok, result} = Client.unquote(operation)(@input, "token")
      assert is_map(result)
    end

    test "#{operation} propagates authorization failures" do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => %{"message" => "denied"}})
      end)

      assert {:error, %{provider: :google}} = Client.unquote(operation)(@input, "token")
    end
  end
end
