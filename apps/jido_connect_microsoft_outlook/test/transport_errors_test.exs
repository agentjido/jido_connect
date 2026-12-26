defmodule Jido.Connect.MicrosoftOutlook.TransportErrorsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.MicrosoftOutlook.Handlers.Actions

  setup {Req.Test, :verify_on_exit!}

  setup do
    previous = Application.fetch_env(:jido_connect_microsoft, :microsoft_req_options)

    Application.put_env(:jido_connect_microsoft, :microsoft_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, value} ->
          Application.put_env(:jido_connect_microsoft, :microsoft_req_options, value)

        :error ->
          Application.delete_env(:jido_connect_microsoft, :microsoft_req_options)
      end
    end)
  end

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
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :timeout))
      input = %{message_id: "m", draft_id: "d", folder_id: "f", query: "draft"}

      assert {:error, %ProviderError{provider: :microsoft}} =
               unquote(handler).run(input, @runtime)
    end
  end

  test "sending also accepts a successful empty response" do
    Req.Test.expect(__MODULE__, &Plug.Conn.send_resp(&1, 204, ""))
    assert {:ok, %{sent: true}} = Actions.SendMessage.run(%{}, @runtime)
  end
end
