defmodule Jido.Connect.Google.Drive.PayloadValidationTest do
  use ExUnit.Case, async: true
  alias Jido.Connect.Google.Drive.Client.Response
  alias Jido.Connect.Google.Drive.Normalizer

  test "rejects non-object resources" do
    for normalize <- [
          &Normalizer.file/1,
          &Normalizer.folder/1,
          &Normalizer.permission/1,
          &Normalizer.about/1,
          &Normalizer.change/1,
          &Normalizer.channel/1,
          &Normalizer.revision/1,
          &Normalizer.comment/1,
          &Normalizer.reply/1,
          &Normalizer.shared_drive/1
        ] do
      assert {:error, _} = normalize.(nil)
    end

    refute Normalizer.folder?(nil)
    assert {:error, :timeout} = Response.file_to_folder({:error, :timeout})
  end

  test "validates nested permissions and replies" do
    for invalid <- ["bad", [nil]] do
      assert {:error, _} = Normalizer.file(%{"permissions" => invalid})
      assert {:error, _} = Normalizer.comment(%{"replies" => invalid})
    end

    assert {:ok, %{size: 12, permissions: []}} =
             Normalizer.file(%{"id" => "f", "size" => 12, "permissions" => []})

    assert {:ok, %{size: nil}} = Normalizer.file(%{"id" => "f", "size" => "bad"})
    assert {:ok, %{replies: []}} = Normalizer.comment(%{"id" => "c", "replies" => []})
  end

  test "reads content types from list headers and tolerates missing headers" do
    for headers <- [
          [nil, {"Date", "today"}, {"Content-Type", "text/plain; charset=utf-8"}],
          %{"content-type" => "text/plain"}
        ] do
      assert {:ok, %{mime_type: "text/plain", content: "abc"}} =
               Response.handle_file_content_response(
                 {:ok, %{status: 200, headers: headers, body: "abc"}},
                 %{}
               )
    end

    for headers <- [nil, %{}] do
      assert {:ok, result} =
               Response.handle_file_content_response(
                 {:ok, %{status: 200, headers: headers, body: "abc"}},
                 %{}
               )

      refute Map.has_key?(result, :mime_type)
    end

    assert {:error, _} =
             Response.handle_file_content_response({:ok, %{status: 200, body: %{}}}, %{})
  end

  test "rejects malformed collections" do
    assert {:error, _} =
             Response.handle_file_list_response({:ok, %{status: 200, body: %{"files" => 42}}})
  end
end
