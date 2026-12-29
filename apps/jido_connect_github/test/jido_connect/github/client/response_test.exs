defmodule Jido.Connect.GitHub.Client.ResponseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error
  alias Jido.Connect.GitHub.Client

  setup {Req.Test, :verify_on_exit!}

  test "normalizes error responses" do
    Req.Test.stub(:github_api, fn conn ->
      conn
      |> Plug.Conn.put_status(403)
      |> Req.Test.json(%{message: "Resource not accessible"})
    end)

    assert {:error,
            %Error.ProviderError{
              provider: :github,
              reason: :http_error,
              status: 403,
              details: %{message: "Resource not accessible"}
            }} =
             Client.fetch_authenticated_user("token")
  end

  test "normalizes malformed successful responses" do
    Req.Test.stub(:github_api, fn conn ->
      Req.Test.json(conn, %{unexpected: true})
    end)

    assert {:error,
            %Error.ProviderError{
              provider: :github,
              reason: :invalid_response,
              details: %{body_summary: %{type: :map, keys: ["unexpected"]}}
            }} = Client.list_issues("org/repo", "open", "token")
  end
end
