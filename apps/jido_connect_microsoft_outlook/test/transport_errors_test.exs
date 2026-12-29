defmodule Jido.Connect.MicrosoftOutlook.TransportErrorsTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions

  setup {Req.Test, :verify_on_exit!}

  @runtime %{credentials: %{access_token: "fixture"}}

  for handler <- [
        Actions.CreateDraft,
        Actions.GetFolder,
        Actions.GetMessage,
        Actions.GetProfile,
        Actions.ListFolders,
        Actions.ListMessages,
        Actions.ReplyAllMessage,
        Actions.ReplyMessage,
        Actions.SendDraft,
        Actions.SendMessage,
        Actions.UpdateDraft
      ] do
    test "#{inspect(handler)} reports a transport timeout" do
      Req.Test.expect(:microsoft_graph, &Req.Test.transport_error(&1, :timeout))
      input = %{message_id: "m", draft_id: "d", folder_id: "f", query: "draft"}

      assert {:error, %ProviderError{provider: :microsoft}} =
               unquote(handler).run(input, @runtime)
    end
  end

  test "sending also accepts a successful empty response" do
    Req.Test.expect(:microsoft_graph, &Plug.Conn.send_resp(&1, 204, ""))
    assert {:ok, %{sent: true}} = Actions.SendMessage.run(%{}, @runtime)
  end
end
