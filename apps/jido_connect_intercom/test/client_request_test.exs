defmodule Jido.Connect.Intercom.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Intercom.Client
  alias Jido.Connect.Intercom.Client.Transport
  alias Jido.Connect.Intercom.Handlers.Actions
  alias Jido.Connect.Intercom.ScopeResolver

  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_intercom, :intercom_req_options)

    Application.put_env(:jido_connect_intercom, :intercom_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_intercom, :intercom_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_intercom, :intercom_req_options)
      end
    end)
  end

  @requests [
    {:list_contacts, ["token"]},
    {:search_contacts, ["demo", "token"]},
    {:get_contact, ["one", "token"]},
    {:list_conversations, ["token"]},
    {:search_conversations, ["demo", "token"]},
    {:get_conversation, ["one", "token"]},
    {:list_admins, ["token"]},
    {:list_teams, ["token"]},
    {:create_contact,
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
    {:update_contact,
     [
       "one",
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
    {:reply_conversation,
     [
       "one",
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
    {:add_note,
     [
       "one",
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
    {:assign_conversation,
     [
       "one",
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
    {:tag_contact, ["one", ["one"], "token"]},
    {:untag_contact, ["one", ["one"], "token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :intercom}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  @input %{
    name: "Demo",
    body: "note",
    email: "alice@example.org",
    contact_id: "one",
    contact_ids: ["one"],
    conversation_id: "two",
    admin_id: "three",
    tag_id: "four",
    per_page: 3,
    query: "role:lead",
    custom_attributes: %{}
  }
  @context %{credentials: %{access_token: "token"}}

  for action <- [
        Actions.AddNote,
        Actions.AssignConversation,
        Actions.CreateContact,
        Actions.GetContact,
        Actions.GetConversation,
        Actions.ListAdmins,
        Actions.ListContacts,
        Actions.ListConversations,
        Actions.ListTeams,
        Actions.ReplyConversation,
        Actions.SearchContacts,
        Actions.SearchConversations,
        Actions.TagContact,
        Actions.UntagContact,
        Actions.UpdateContact
      ] do
    test "#{action} returns a normalized result from the default client" do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, response(unquote(action))) end)
      assert {:ok, result} = unquote(action).run(@input, @context)
      assert is_map(result)
    end
  end

  defp response(action) do
    case action do
      Actions.ListAdmins ->
        %{"admins" => [fixture("admin")]}

      Actions.ListTeams ->
        %{"teams" => [fixture("team")]}

      Actions.GetConversation ->
        %{"conversation" => fixture("conversation")}

      action when action in [Actions.ListConversations, Actions.SearchConversations] ->
        %{"conversations" => [fixture("conversation")]}

      action when action in [Actions.ListContacts, Actions.SearchContacts] ->
        %{"data" => [fixture("contact")]}

      action when action in [Actions.TagContact, Actions.UntagContact] ->
        %{"tag" => fixture("tag")}

      action
      when action in [Actions.AddNote, Actions.ReplyConversation, Actions.AssignConversation] ->
        %{"conversation_part" => fixture("conversation_part")}

      _ ->
        %{"contact" => fixture("contact")}
    end
  end

  defp fixture(name) do
    Path.join(__DIR__, "fixtures/intercom/#{name}_common.json") |> File.read!() |> Jason.decode!()
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{intercom_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  test "the default request maps provider failures to reasons" do
    assert %Req.Request{} = Transport.request("token")

    for {status, body, reason} <- [
          {404, %{"message" => "gone"}, :http_error},
          {429, %{"errors" => [%{"message" => "busy"}]}, :rate_limited},
          {503, %{"description" => "offline"}, :server_error}
        ] do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(status) |> Req.Test.json(body)
      end)

      assert {:error, %{reason: ^reason}} = Client.list_contacts("token")
    end

    Req.Test.stub(__MODULE__, fn conn -> Req.Test.transport_error(conn, :timeout) end)
    assert {:error, %{provider: :intercom}} = Client.list_contacts("token")
  end

  test "rejects absent and invalid objects and search collections" do
    for body <- [%{}, []] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, _} = Client.search_contacts("role:lead", "token")
      assert {:error, _} = Client.list_conversations("token")
      assert {:error, _} = Client.get_contact("id", "token")
    end

    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{"contact" => %{"id" => %{}}}) end)

    assert {:error, %{reason: :invalid_response}} =
             Client.create_contact(%{custom_attributes: %{plan: "pro"}}, "token")
  end

  test "selects distinct read and write scopes by action ID" do
    assert ScopeResolver.required_scopes(%{id: "intercom.contact.get"}, %{}, nil) == [
             "contacts:read"
           ]

    assert ScopeResolver.required_scopes(%{action_id: "intercom.contact.create"}, %{}, nil) == [
             "contacts:write"
           ]

    assert ScopeResolver.required_scopes(%{}, %{}, nil) == []
  end

  test "reports invalid nested conversation and tag IDs" do
    broken = %{"id" => %{}}

    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{
        "conversation" => broken,
        "tag" => broken,
        "conversation_part" => broken
      })
    end)

    assert {:error, _} = Client.get_conversation("id", "token")
    assert {:error, _} = Client.tag_contact("tag", ["id"], "token")
    assert {:error, _} = Client.assign_conversation("id", %{assignee_id: "u"}, "token")
  end
end
