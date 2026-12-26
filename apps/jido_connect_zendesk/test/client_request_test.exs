defmodule Jido.Connect.Zendesk.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Zendesk.Client
  alias Jido.Connect.Zendesk.Client.Transport
  alias Jido.Connect.Zendesk.Handlers.Actions
  alias Jido.Connect.Zendesk.OAuth

  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_zendesk, :zendesk_req_options)

    Application.put_env(:jido_connect_zendesk, :zendesk_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_zendesk, :zendesk_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_zendesk, :zendesk_req_options)
      end
    end)
  end

  @requests [
    {:list_tickets, ["token"]},
    {:search_tickets, ["demo", "token"]},
    {:get_ticket, [42, "token"]},
    {:list_ticket_comments, [42, "token"]},
    {:list_users, ["token"]},
    {:list_organizations, ["token"]},
    {:create_ticket,
     [
       %{
         title: "demo",
         body: "demo",
         name: "demo",
         team_id: "one",
         subject: "demo",
         comment: "demo"
       },
       "token"
     ]},
    {:update_ticket,
     [
       42,
       %{
         title: "demo",
         body: "demo",
         name: "demo",
         team_id: "one",
         subject: "demo",
         comment: "demo"
       },
       "token"
     ]},
    {:add_ticket_comment, [42, %{body: "demo"}, "token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :zendesk}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  @input %{
    ticket_id: 42,
    query: "status:open",
    body: "note",
    subject: "Ticket",
    priority: "normal",
    page: 2,
    per_page: 3,
    status: "open",
    comment: "note",
    public: true,
    author_id: 1
  }
  @context %{credentials: %{access_token: "token"}}

  for action <- [
        Actions.AddTicketComment,
        Actions.CreateTicket,
        Actions.GetTicket,
        Actions.ListOrganizations,
        Actions.ListTicketComments,
        Actions.ListTickets,
        Actions.ListUsers,
        Actions.SearchTickets,
        Actions.UpdateTicket
      ] do
    test "#{action} returns a normalized result from the default client" do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, response(unquote(action))) end)
      assert {:ok, result} = unquote(action).run(@input, @context)
      assert is_map(result)
    end
  end

  defp response(action) do
    case action do
      Actions.ListTickets ->
        %{"tickets" => [fixture("ticket")]}

      Actions.SearchTickets ->
        %{"results" => [fixture("ticket")]}

      Actions.ListUsers ->
        %{"users" => [fixture("user")]}

      Actions.ListOrganizations ->
        %{"organizations" => [fixture("organization")]}

      Actions.ListTicketComments ->
        %{"comments" => [fixture("comment")]}

      Actions.AddTicketComment ->
        %{"audit" => %{"ticket_id" => 42, "events" => [%{"type" => "Comment", "body" => "note"}]}}

      _ ->
        %{"ticket" => fixture("ticket")}
    end
  end

  defp fixture(name) do
    Path.join(__DIR__, "fixtures/zendesk/#{name}_common.json") |> File.read!() |> Jason.decode!()
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{zendesk_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  test "the default request maps provider failures to reasons" do
    assert %Req.Request{} = Transport.request("token")

    for {status, body, reason} <- [
          {404, %{"message" => "gone"}, :http_error},
          {429, %{"errors" => [%{"message" => "busy"}]}, :http_error},
          {503, %{"description" => "offline"}, :http_error}
        ] do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(status) |> Req.Test.json(body)
      end)

      assert {:error, %{reason: ^reason}} = Client.list_tickets("token")
    end

    Req.Test.stub(__MODULE__, fn conn -> Req.Test.transport_error(conn, :timeout) end)
    assert {:error, %{provider: :zendesk}} = Client.list_tickets("token")
  end

  test "API token authentication uses the email and token path" do
    request = Transport.token_request("agent@example.org", "secret")

    assert Req.Request.get_header(request, "authorization") == [
             "Basic " <> Base.encode64("agent@example.org/token:secret")
           ]
  end

  test "rejects absent and malformed result lists" do
    for body <- [%{}, []] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, _} = Client.list_users("token")
      assert {:error, _} = Client.search_tickets("query", "token")
    end
  end

  test "maps failed code and refresh requests to provider errors" do
    key = :zendesk_oauth_req_options
    previous = Application.fetch_env(:jido_connect_zendesk, key)
    Application.put_env(:jido_connect_zendesk, key, plug: {Req.Test, __MODULE__}, retry: false)

    on_exit(fn ->
      case previous do
        {:ok, opts} -> Application.put_env(:jido_connect_zendesk, key, opts)
        :error -> Application.delete_env(:jido_connect_zendesk, key)
      end
    end)

    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.method == "POST"
      conn |> Conn.put_status(400) |> Req.Test.json(%{"error_description" => "denied"})
    end)

    opts = [
      subdomain: "example",
      client_id: "test",
      client_secret: "test",
      redirect_uri: "https://example.org"
    ]

    assert {:error, _} = OAuth.exchange_code("code", opts)
    assert {:error, _} = OAuth.refresh_token("refresh", opts)
  end
end
