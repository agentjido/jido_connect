defmodule Jido.Connect.Calendly.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Calendly.Client
  alias Jido.Connect.Calendly.Handlers.Actions
  alias Jido.Connect.Calendly.Normalizer
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_calendly, :calendly_req_options)

    Application.put_env(:jido_connect_calendly, :calendly_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_calendly, :calendly_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_calendly, :calendly_req_options)
      end
    end)
  end

  @params %{
    uri: "https://api.calendly.com/users/one",
    event_uri: "https://api.calendly.com/scheduled_events/two",
    callback_url: "https://example.org",
    events: ["invitee.created"],
    scope: "user"
  }
  @requests [
    {:list_event_types, [@params, "token"]},
    {:get_event_type, [@params, "token"]},
    {:list_scheduled_events, [@params, "token"]},
    {:get_scheduled_event, [@params, "token"]},
    {:list_invitees, [@params, "token"]},
    {:get_invitee, [@params, "token"]},
    {:cancel_invitee, [@params, "token"]},
    {:create_webhook, [@params, "token"]},
    {:list_webhooks, [@params, "token"]},
    {:delete_webhook, [@params, "token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :calendly}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  test "handles empty pages and subscriptions deleted without a body" do
    Req.Test.stub(__MODULE__, fn conn ->
      case conn.method do
        "DELETE" ->
          Conn.send_resp(conn, 204, "")

        "GET" ->
          Req.Test.json(conn, %{
            "collection" => [],
            "pagination" => %{"count" => 0, "previous" => nil, "next" => nil}
          })
      end
    end)

    assert {:ok, %{items: []}} = Client.list_invitees(@params, "token")
    assert {:ok, %{items: []}} = Client.list_scheduled_events(@params, "token")
    assert {:ok, %{items: []}} = Client.list_event_types(@params, "token")
    assert {:ok, %{items: []}} = Client.list_webhooks(@params, "token")
    assert {:ok, %{deleted: true}} = Client.delete_webhook(@params, "token")
  end

  test "rejects malformed success responses" do
    for body <- [%{}, []] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, %{reason: :invalid_response}} = Client.get_invitee(@params, "token")
      assert {:error, %{reason: :invalid_response}} = Client.get_event_type(@params, "token")
      assert {:error, %{reason: :invalid_response}} = Client.list_invitees(@params, "token")
      assert {:error, %{reason: :invalid_response}} = Client.get_scheduled_event(@params, "token")
      assert {:error, %{reason: :invalid_response}} = Client.list_event_types(@params, "token")
      assert {:error, %{reason: :invalid_response}} = Client.list_webhooks(@params, "token")
    end
  end

  test "validates client selection, credentials and required mutation fields" do
    assert Client.resolve(%{}) == Client
    assert Client.resolve(%{calendly_client: __MODULE__}) == __MODULE__
    assert Client.credential_token(%{access_token: "token"}) == "token"
    ctx = %{credentials: %{}}
    assert {:error, _} = Actions.CancelInvitee.run(%{}, ctx)
    assert {:error, _} = Actions.CreateWebhook.run(%{}, ctx)
    assert {:error, _} = Actions.CreateWebhook.run(%{callback_url: "https://example.org"}, ctx)
  end

  test "preserves positions for invalid entries and retains pagination" do
    input = %{
      "collection" => [nil, %{"uri" => 42}],
      "pagination" => %{"count" => 2, "previous" => nil, "next" => nil}
    }

    for normalize <- [
          &Normalizer.event_type_list/1,
          &Normalizer.invitee_list/1,
          &Normalizer.scheduled_event_list/1,
          &Normalizer.webhook_subscription_list/1
        ] do
      assert {:ok, %{items: [nil, nil], pagination: %{count: 2}}} = normalize.(input)
    end
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{calendly_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end
end
