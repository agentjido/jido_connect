defmodule Jido.Connect.Airtable.ClientRequestsTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Airtable.{Base, Client, Record, Table}

  @app :jido_connect_airtable
  @key :airtable_req_options
  @table %{base_id: "app1", table_id: "tbl1"}
  @record Map.put(@table, :record_id, "rec1")

  setup do
    previous = Application.fetch_env(@app, @key)
    Application.put_env(@app, @key, plug: {Req.Test, __MODULE__})

    on_exit(fn ->
      case previous do
        {:ok, value} -> Application.put_env(@app, @key, value)
        :error -> Application.delete_env(@app, @key)
      end
    end)

    :ok
  end

  defp expect_request(method, path, response, check \\ fn _ -> :ok end) do
    Req.Test.expect(__MODULE__, fn conn ->
      assert conn.method == method
      assert conn.request_path == path
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer fixture"]
      check.(conn)
      Req.Test.json(conn, response)
    end)
  end

  test "lists a base, reads its schema and returns the next table offset" do
    expect_request("GET", "/v0/meta/bases", %{bases: [%{id: "app1"}]})
    assert {:ok, [%Base{base_id: "app1"}]} = Client.list_bases(%{}, "fixture")
    expect_request("GET", "/v0/meta/bases/app1", %{id: "app1"})
    assert {:ok, %Base{base_id: "app1"}} = Client.get_base(@table, "fixture")

    expect_request("GET", "/v0/meta/bases/app1/tables", %{tables: [%{id: "tbl1"}], offset: "more"})

    assert {:ok, %{tables: [%Table{table_id: "tbl1"}], offset: "more"}} =
             Client.list_tables(@table, "fixture")
  end

  test "translates the formula and sort options for record queries" do
    options = %{fields: ["Title", "A&B"], filter_by_formula: "TRUE()", sort: [%{field: "Title"}]}

    expect_request("GET", "/v0/app1/tbl1", %{records: [%{id: "rec1"}]}, fn conn ->
      assert for({"fields[]", field} <- URI.query_decoder(conn.query_string), do: field) == [
               "Title",
               "A&B"
             ]

      query = URI.decode_query(conn.query_string)
      assert query["filterByFormula"] == "TRUE()"
      assert Jason.decode!(query["sort"]) == [%{"field" => "Title"}]
    end)

    assert {:ok, %{records: [%Record{record_id: "rec1"}]}} =
             Client.list_records(Map.merge(@table, options), "fixture")
  end

  for {operation, method, suffix} <- [
        {:get_record, "GET", "/rec1"},
        {:create_record, "POST", ""},
        {:update_record, "PATCH", "/rec1"},
        {:delete_record, "DELETE", "/rec1"}
      ] do
    test "#{operation} targets the correct resource" do
      expect_request(unquote(method), "/v0/app1/tbl1" <> unquote(suffix), %{id: "rec1"})
      params = Map.put(@record, :fields, %{"Title" => "Draft"})
      assert {:ok, %Record{record_id: "rec1"}} = Client.unquote(operation)(params, "fixture")
    end
  end

  test "batch operations use the collection and normalize the response" do
    fields = %{"Title" => "Draft"}
    result = %{records: [%{id: "rec1"}]}
    expect_request("POST", "/v0/app1/tbl1", result)

    assert {:ok, [%Record{record_id: "rec1"}]} =
             Client.create_records(Map.put(@table, :records, [fields]), "fixture")

    expect_request("PATCH", "/v0/app1/tbl1", result)
    updates = [%{id: "rec1", fields: fields}]

    assert {:ok, [%Record{record_id: "rec1"}]} =
             Client.update_records(Map.put(@table, :records, updates), "fixture")

    expect_request("DELETE", "/v0/app1/tbl1", result, fn conn ->
      assert Enum.to_list(URI.query_decoder(conn.query_string)) == [
               {"records[]", "rec1"},
               {"records[]", "rec2"}
             ]
    end)

    assert {:ok, [%Record{record_id: "rec1"}]} =
             Client.delete_records(Map.put(@table, :record_ids, ["rec1", "rec2"]), "fixture")
  end

  for operation <- [
        :list_bases,
        :get_base,
        :list_tables,
        :list_records,
        :get_record,
        :create_record,
        :update_record,
        :delete_record,
        :create_records,
        :update_records,
        :delete_records
      ] do
    test "#{operation} rejects a malformed success and preserves transport errors" do
      handler = unquote(:"handle_#{operation}_response")

      assert {:error, %{reason: :invalid_response}} =
               apply(Client.Response, handler, [{:ok, %{status: 200, body: "invalid"}}])

      assert {:error, %Jido.Connect.Error.ProviderError{}} =
               apply(Client.Response, handler, [{:error, :timeout}])
    end
  end
end
