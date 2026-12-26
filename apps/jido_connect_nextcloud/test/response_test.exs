defmodule Jido.Connect.Nextcloud.ResponseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Nextcloud.Client.XML
  alias Jido.Connect.Nextcloud.Handlers.Actions.Helpers
  alias Jido.Connect.Nextcloud.Normalizer

  test "OCS accepts supported status formats and responses without metadata" do
    for meta <- [%{"status" => "ok"}, %{statuscode: 100}, %{status: "ok"}] do
      assert {:ok, []} = Normalizer.ocs_data(%{"ocs" => %{"meta" => meta, "data" => []}})
    end

    assert {:ok, []} = Normalizer.ocs_data(%{"ocs" => %{"data" => []}})

    assert {:ok, nil} =
             Normalizer.ocs_data("<ocs><meta><statuscode>100</statuscode></meta></ocs>")

    assert {:error, :ocs_error} =
             Normalizer.ocs_data("<ocs><meta><statuscode>403</statuscode></meta></ocs>")

    assert {:error, :invalid_ocs_response} = Normalizer.ocs_data(nil)
  end

  test "invalid share entries fail the whole list" do
    assert {:error, :invalid_share} = Normalizer.shares(%{"element" => [nil]})
    assert {:error, :invalid_sharee} = Normalizer.sharees([nil])
    assert {:ok, []} = Normalizer.shares(nil)
    assert %{available?: false} = Normalizer.office_capabilities(nil)
    assert {:error, :invalid_office_launch} = Normalizer.office_launch(nil)
  end

  test "DAV supports short file URLs, root names and paths without a login" do
    xml =
      "<response><href>/files/ada/test%20file</href><prop><size>unknown</size></prop></response>"

    assert {:ok, doc} = XML.parse_document(xml)

    assert %{name: "test file", path: "/test file", size: nil} =
             Normalizer.dav_node(doc, login_name: "ada")

    assert %{path: "/files/ada/test file"} = Normalizer.dav_node(doc)
    assert {:ok, root} = XML.parse_document("<response><href>/</href></response>")
    assert %{name: "/"} = Normalizer.dav_node(root)
    assert {:ok, [_]} = Normalizer.dav_nodes("<multistatus>#{xml}</multistatus>")
    assert {:error, :invalid_dav_response} = Normalizer.dav_nodes(nil)
  end

  test "action helpers surface invalid bodies and transport errors" do
    bad = {:ok, %{status: 200, body: %{}}}
    assert {:error, _} = Helpers.handle_dav_nodes_response(bad)
    assert {:error, _} = Helpers.handle_dav_nodes_response({:error, :timeout})

    assert {:error, :invalid_ocs_response} =
             Helpers.handle_ocs_response(bad, &Normalizer.shares/1, "failed")

    assert {:error, _} =
             Helpers.handle_ocs_response({:error, :timeout}, &Normalizer.shares/1, "failed")

    assert {:error, _} = Helpers.truthy_status({:error, :timeout}, [204], %{}, "failed")

    assert {:error, _} =
             Helpers.truthy_status({:ok, %{status: 403, body: "denied"}}, [204], %{}, "failed")

    assert is_nil(Helpers.header(%{}, "etag"))
  end
end
