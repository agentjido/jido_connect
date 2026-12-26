defmodule Jido.Connect.Google.Slides.HandlerResultsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Google.Slides.Handlers.Actions

  def get_presentation(%{id: "deck"}, "token"),
    do: {:ok, %{slides: [URI.parse("https://example.org")]}}

  def create_presentation(%{title: "Demo"}, "token"), do: {:ok, %{title: "Demo"}}

  def get_page_thumbnail(%{page: "p"}, "token"),
    do: {:ok, %{url: URI.parse("https://example.org")}}

  def batch_update(%{requests: []}, "token"), do: {:ok, %{replies: ["done"]}}

  test "actions pass the input and token through and return nested plain maps" do
    ctx = %{credentials: %{google_slides_client: __MODULE__, access_token: "token"}}
    url = Map.from_struct(URI.parse("https://example.org"))

    assert Actions.GetPresentation.run(%{id: "deck"}, ctx) ==
             {:ok, %{presentation: %{slides: [url]}}}

    assert Actions.CreatePresentation.run(%{title: "Demo"}, ctx) ==
             {:ok, %{presentation: %{title: "Demo"}}}

    assert Actions.GetPageThumbnail.run(%{page: "p"}, ctx) == {:ok, %{thumbnail: %{url: url}}}

    assert Actions.BatchUpdatePresentation.run(%{requests: []}, ctx) ==
             {:ok, %{batch_update_result: %{replies: ["done"]}}}
  end
end
