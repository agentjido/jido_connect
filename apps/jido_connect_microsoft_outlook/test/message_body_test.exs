defmodule Jido.Connect.MicrosoftOutlook.MessageBodyTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions.MessageBody

  test "a draft patch can clear recipients without changing the subject or body" do
    assert MessageBody.draft(%{}) == %{}
    assert MessageBody.draft(%{to: [], cc: ["unused"]}) == %{"toRecipients" => []}
  end

  test "the send envelope supports all recipient forms and preserves HTML" do
    address = "reader@example.test"
    recipient = %{"emailAddress" => %{"address" => address}}

    assert MessageBody.envelope(%{
             to: [address],
             cc: [%{address: address}],
             bcc: [recipient],
             reply_to: [address],
             body: "<p>Example</p>",
             content_type: "html"
           }) == %{
             "message" => %{
               "toRecipients" => [recipient],
               "ccRecipients" => [recipient],
               "bccRecipients" => [recipient],
               "replyTo" => [recipient],
               "body" => %{"contentType" => "html", "content" => "<p>Example</p>"}
             }
           }
  end

  test "empty optional recipient lists do not add keys" do
    assert MessageBody.envelope(%{cc: [], bcc: [], reply_to: []}) == %{"message" => %{}}
  end
end
