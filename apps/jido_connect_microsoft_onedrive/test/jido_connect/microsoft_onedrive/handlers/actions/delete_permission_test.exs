defmodule Jido.Connect.MicrosoftOnedrive.Handlers.Actions.DeletePermissionTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MicrosoftOnedrive.Handlers.Actions.DeletePermission

  describe "run/2" do
    test "deletes a permission from a drive item" do
      Req.Test.stub(:microsoft_graph, fn conn ->
        assert conn.method == "DELETE"
        assert conn.request_path == "/me/drive/items/01ABCD1234/permissions/PERM1"
        assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer test-token"]

        conn |> Plug.Conn.put_status(204) |> Plug.Conn.send_resp(204, "")
      end)

      context = %{credentials: %{access_token: "test-token"}}

      assert {:ok, %{deleted: true, permission_id: "PERM1"}} =
               DeletePermission.run(%{item_id: "01ABCD1234", permission_id: "PERM1"}, context)
    end

    test "returns error when item_id is missing" do
      context = %{credentials: %{access_token: "test-token"}}

      assert {:error, :item_id_required} =
               DeletePermission.run(%{permission_id: "PERM1"}, context)
    end

    test "returns error when permission_id is missing" do
      context = %{credentials: %{access_token: "test-token"}}

      assert {:error, :permission_id_required} =
               DeletePermission.run(%{item_id: "01ABCD1234"}, context)
    end

    test "returns error when access token is missing" do
      assert {:error, :missing_access_token} = DeletePermission.run(%{}, %{})
    end

    test "returns error for HTTP 403" do
      Req.Test.stub(:microsoft_graph, fn conn ->
        Req.Test.json(conn |> Plug.Conn.put_status(403), %{
          "error" => %{"code" => "accessDenied", "message" => "Access is denied."}
        })
      end)

      context = %{credentials: %{access_token: "test-token"}}

      assert {:error, %Jido.Connect.Error.ProviderError{provider: :microsoft, status: 403}} =
               DeletePermission.run(%{item_id: "restricted", permission_id: "PERM1"}, context)
    end

    test "returns error for HTTP 404" do
      Req.Test.stub(:microsoft_graph, fn conn ->
        Req.Test.json(conn |> Plug.Conn.put_status(404), %{
          "error" => %{"message" => "The specified permission was not found."}
        })
      end)

      context = %{credentials: %{access_token: "test-token"}}

      assert {:error, %Jido.Connect.Error.ProviderError{provider: :microsoft}} =
               DeletePermission.run(
                 %{item_id: "01ABCD1234", permission_id: "nonexistent"},
                 context
               )
    end
  end
end
