defmodule Jido.Connect.MicrosoftOnedrive.Handlers.Actions.GetDriveTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MicrosoftOnedrive.Handlers.Actions.GetDrive

  describe "run/2" do
    test "fetches the authenticated user's default drive" do
      Req.Test.stub(:microsoft_graph, fn conn ->
        assert conn.method == "GET"
        assert conn.request_path == "/me/drive"
        assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer test-token"]

        Req.Test.json(conn, %{
          "id" => "b!DRIVE1",
          "driveType" => "personal",
          "name" => "OneDrive",
          "webUrl" => "https://contoso-my.sharepoint.com/personal/user/Documents",
          "quota" => %{
            "total" => 1_099_511_627_776,
            "used" => 536_870_912,
            "remaining" => 1_098_974_756_864,
            "state" => "normal"
          },
          "owner" => %{
            "user" => %{"displayName" => "Adele Vance", "email" => "adele@contoso.com"}
          }
        })
      end)

      context = %{credentials: %{access_token: "test-token"}}
      assert {:ok, %{drive: drive}} = GetDrive.run(%{}, context)

      assert drive.drive_id == "b!DRIVE1"
      assert drive.drive_type == "personal"
      assert drive.name == "OneDrive"
      assert drive.quota["total"] == 1_099_511_627_776
    end

    test "returns error when access token is missing" do
      assert {:error, :missing_access_token} = GetDrive.run(%{}, %{})
    end

    test "returns error for HTTP error responses" do
      Req.Test.stub(:microsoft_graph, fn conn ->
        Req.Test.json(conn |> Plug.Conn.put_status(401), %{
          "error" => %{"message" => "Invalid authentication token."}
        })
      end)

      context = %{credentials: %{access_token: "test-token"}}

      assert {:error, %Jido.Connect.Error.ProviderError{provider: :microsoft}} =
               GetDrive.run(%{}, context)
    end
  end
end
