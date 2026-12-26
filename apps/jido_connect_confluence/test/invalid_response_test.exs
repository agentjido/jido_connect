defmodule Jido.Connect.Confluence.InvalidResponseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Confluence.Client.Normalizer

  test "malformed responses do not produce space or page references" do
    assert :error = Normalizer.space(nil, "OPS", %{})
    assert :error = Normalizer.space_ref(nil, "OPS")
    assert :error = Normalizer.space_ref(%{"results" => false}, "OPS")
    assert :error = Normalizer.page_list(nil, %{}, %{})
    assert :error = Normalizer.page(nil, "page-1", 20, %{})
    assert :error = Normalizer.page_metadata(nil)
  end

  test "missing mutation payloads do not produce effects" do
    assert :error = Normalizer.page_effect(nil, "created", nil, nil, "space-1")
    assert :error = Normalizer.delete_effect("")
  end
end
