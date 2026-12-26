defmodule Jido.Connect.Salesforce.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Salesforce.Client
  alias Jido.Connect.Salesforce.Client.Params

  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_salesforce, :salesforce_req_options)

    Application.put_env(:jido_connect_salesforce, :salesforce_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_salesforce, :salesforce_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_salesforce, :salesforce_req_options)
      end
    end)
  end

  @params %{
    sobject_type: "Contact",
    record_id: "one",
    contact_id: "one",
    task_id: "one",
    lead_id: "one",
    soql: "SELECT Id FROM Contact",
    next_records_url: "/services/data/v60.0/query/next",
    fields: ["Id"]
  }
  @requests [
    {:get_contact, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:list_contacts, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:create_contact, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:update_contact, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:create_lead, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:update_lead, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:create_task, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:update_task, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:query, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:get_record, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:create_record,
     [
       %{@params | fields: %{"Name" => "demo"}},
       %{access_token: "token", instance_url: "https://example.org"}
     ]},
    {:update_record,
     [
       %{@params | fields: %{"Name" => "demo"}},
       %{access_token: "token", instance_url: "https://example.org"}
     ]},
    {:describe_object, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:list_recent, [@params, %{access_token: "token", instance_url: "https://example.org"}]},
    {:query_more, [@params, %{access_token: "token", instance_url: "https://example.org"}]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:error, %{provider: :salesforce}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{salesforce_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  @credentials %{access_token: "token", instance_url: "https://example.org"}
  test "normalizes contact reads and pagination and rejects malformed lists" do
    contact = %{"Id" => "one", "FirstName" => "Alice"}
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, contact) end)
    assert {:ok, %{contact_id: "one"}} = Client.get_contact(@params, @credentials)

    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"records" => [contact], "totalSize" => 1})
    end)

    assert {:ok, %{items: [%{contact_id: "one"}], pagination: %{total_size: 1}}} =
             Client.list_contacts(@params, @credentials)

    for body <- [[], %{"records" => 42}, %{"records" => [42]}] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, body) end)
      assert {:error, _} = Client.list_contacts(@params, @credentials)
    end
  end

  test "creates require an ID and updates accept an empty success" do
    params = %{@params | fields: %{"Name" => "Demo"}}

    for operation <- [:create_contact, :create_lead, :create_task, :create_record] do
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{"id" => "one"}) end)
      assert {:ok, %{success: true}} = apply(Client, operation, [params, @credentials])
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{}) end)
      assert {:error, _} = apply(Client, operation, [params, @credentials])
    end

    Req.Test.stub(__MODULE__, fn conn -> Conn.send_resp(conn, 204, "") end)

    for operation <- [:update_contact, :update_task, :update_lead, :update_record] do
      assert {:ok, %{success: true}} = apply(Client, operation, [params, @credentials])
    end
  end

  test "encodes contact filters and optional query limits" do
    assert Params.contacts_soql() =~ Enum.join(Params.default_contact_fields(), ", ")

    assert Params.contacts_soql(fields: ["Id"], where: "LastName = 'Demo'", limit: 5, offset: 2) ==
             "SELECT Id FROM Contact WHERE LastName = 'Demo' LIMIT 5 OFFSET 2"

    assert %{"FirstName" => "Demo"} = Params.contact_write_body(%{first_name: "Demo"})
  end

  test "rejects malformed object descriptors" do
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, []) end)
    assert {:error, _} = Client.describe_object(@params, @credentials)
    assert {:error, _} = Client.get_record(Map.delete(@params, :fields), @credentials)
  end
end
