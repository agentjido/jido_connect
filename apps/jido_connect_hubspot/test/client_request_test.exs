defmodule Jido.Connect.HubSpot.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.HubSpot.Checkpoint
  alias Jido.Connect.HubSpot.Client
  alias Jido.Connect.HubSpot.Handlers.Triggers.{ContactChangedPoller, DealChangedPoller}
  alias Jido.Connect.HubSpot.Webhook

  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_hubspot, :hubspot_req_options)

    Application.put_env(:jido_connect_hubspot, :hubspot_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_hubspot, :hubspot_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_hubspot, :hubspot_req_options)
      end
    end)
  end

  @params %{
    contact_id: "one",
    company_id: "one",
    deal_id: "one",
    query: "demo",
    body: "note"
  }
  @requests [
    {:get_contact, [@params, "token"]},
    {:list_contacts, [@params, "token"]},
    {:search_contacts, [@params, "token"]},
    {:create_contact, [@params, "token"]},
    {:update_contact, [@params, "token"]},
    {:get_company, [@params, "token"]},
    {:list_companies, [@params, "token"]},
    {:search_companies, [@params, "token"]},
    {:get_deal, [@params, "token"]},
    {:list_deals, [@params, "token"]},
    {:search_deals, [@params, "token"]},
    {:create_deal, [@params, "token"]},
    {:update_deal, [@params, "token"]},
    {:create_note, [@params, "token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :hubspot}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  test "normalizes malformed search and list results as provider errors" do
    for body <- [[], %{"results" => 42}, %{"results" => [nil]}] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, _} = Client.list_contacts(@params, "token")
      assert {:error, _} = Client.search_contacts(@params, "token")
    end
  end

  test "sends all note association types and the owner" do
    Req.Test.stub(__MODULE__, fn conn ->
      {:ok, body, conn} = Conn.read_body(conn)

      assert %{"properties" => %{"hubspot_owner_id" => "u"}, "associations" => associations} =
               Jason.decode!(body)

      assert length(associations) == 4

      Req.Test.json(
        conn,
        Jason.decode!(File.read!(Path.join(__DIR__, "fixtures/hubspot/note_common.json")))
      )
    end)

    params = %{
      body: "note",
      owner_id: "u",
      contact_ids: ["c"],
      company_ids: ["o"],
      deal_ids: ["d"],
      ticket_ids: ["t"]
    }

    assert {:ok, _} = Client.create_note(params, "token")
  end

  test "maps creation and deletion notifications to the right object types" do
    for {event, kind} <- [
          {"company.creation", "created"},
          {"ticket.creation", "created"},
          {"deal.deletion", "deleted"}
        ] do
      assert {:ok, %{change_type: ^kind}} =
               Webhook.normalize_event(%{
                 "objectId" => 1,
                 "eventType" => event,
                 "occurredAt" => "invalid"
               })
    end

    assert {:error, %{reason: :webhook_signature_mismatch}} =
             Webhook.verify_signature("a", "longer")
  end

  test "returns explicit recovery information for an expired checkpoint" do
    {:error, error} = Checkpoint.invalid_response("expired")

    assert {:error, %{reason: :checkpoint_expired, details: details}} =
             Checkpoint.expired("contacts", "old", error)

    assert details.checkpoint == "old"
    assert details.checkpoint_reset == Checkpoint.reset_guidance()
  end

  test "stops at a repeated paging cursor" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"results" => [], "paging" => %{"next" => %{"after" => "cursor"}}})
    end)

    ctx = %{credentials: %{access_token: "token"}, checkpoint: nil}
    assert {:error, %{message: message}} = DealChangedPoller.poll(%{}, ctx)
    assert message =~ "repeated"
    assert {:error, %{message: message}} = ContactChangedPoller.poll(%{}, ctx)
    assert message =~ "repeated"
  end
end
