defmodule Jido.Connect.MicrosoftOnedrive.TransportErrorsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Error.ProviderError
  alias Jido.Connect.MicrosoftOnedrive.Handlers.Actions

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
        Actions.CreateItem,
        Actions.CreatePermission,
        Actions.CreateSharingLink,
        Actions.DeleteItem,
        Actions.DeletePermission,
        Actions.Delta,
        Actions.DownloadContent,
        Actions.GetDrive,
        Actions.GetItem,
        Actions.GetPermission,
        Actions.ListDrives,
        Actions.ListItems,
        Actions.ListPermissions,
        Actions.Search,
        Actions.UpdateItem,
        Actions.UploadItem
      ] do
    test "#{inspect(handler)} reports a transport timeout" do
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :timeout))

      input = %{
        name: "item",
        item_id: "item",
        permission_id: "perm",
        roles: ["read"],
        recipients: [%{email: "u@example.test"}],
        query: "sample"
      }

      assert {:error, %ProviderError{provider: :microsoft}} =
               unquote(handler).run(input, @runtime)
    end
  end
end
