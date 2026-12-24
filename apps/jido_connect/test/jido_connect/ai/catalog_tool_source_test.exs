defmodule Jido.Connect.AI.CatalogToolSourceTest do
  use ExUnit.Case, async: true

  alias Jido.AI.ToolSource
  alias Jido.Connect
  alias Jido.Connect.AI.CatalogToolSource
  alias Jido.Connect.Catalog.Pack
  alias Jido.Connect.CatalogFixtures

  defmodule Handler do
    def run(input, _context), do: {:ok, input}
  end

  defmodule Integration do
    use Jido.Connect

    integration do
      id :ai_catalog_fixture
      name "AI Catalog Fixture"
      category :test
    end

    catalog do
      package :jido_connect
      metadata %{version: "1.0.0"}
    end

    auth do
      api_key :user do
        default? true
        owner :app_user
        subject :user
        label "API key"
        credential_fields [:api_key]
        lease_fields [:api_key]
        scopes ["read"]
        default_scopes ["read"]
      end
    end

    actions do
      action :get_item do
        id "fixture.item.get"
        resource :item
        verb :get
        data_classification :workspace_metadata
        label "Get item"
        description "Get one item."
        handler Handler
        effect :read

        access do
          auth :user
          scopes ["read"]
        end

        input do
          field :id, :string, required?: true
        end

        output do
          field :id, :string, required?: true
        end
      end

      action :update_item do
        id "fixture.item.update"
        resource :item
        verb :update
        data_classification :workspace_metadata
        label "Update item"
        description "Update one item."
        handler Handler
        effect :external_write, confirmation: :required_for_ai

        access do
          auth :user
          scopes ["read"]
        end

        input do
          field :id, :string, required?: true
        end

        output do
          field :id, :string, required?: true
        end
      end
    end
  end

  defmodule TwinIntegration do
    use Jido.Connect

    integration do
      id :ai_catalog_twin
      name "AI Catalog Twin"
      category :test
    end

    catalog do
      package :jido_connect
      metadata %{version: "1.0.0"}
    end

    auth do
      api_key :user do
        default? true
        owner :app_user
        subject :user
        label "API key"
        credential_fields [:api_key]
        lease_fields [:api_key]
        scopes ["read"]
        default_scopes ["read"]
      end
    end

    actions do
      action :get_item do
        id "fixture.item.get"
        resource :item
        verb :get
        data_classification :workspace_metadata
        label "Get twin item"
        handler Handler
        effect :read

        access do
          auth :user
          scopes ["read"]
        end

        input do
          field :id, :string, required?: true
        end

        output do
          field :id, :string, required?: true
        end
      end
    end
  end

  test "loads reviewed catalog Actions as portable Jido AI tools" do
    assert {:ok, source} = CatalogToolSource.new(Integration, pack())

    assert {:ok, [tool]} =
             ToolSource.load(%{jido_ai_tool_sources: [source]})

    assert tool.name == "fixture_item_get"
    assert tool.description == "Get one item."
    assert tool.strict
    assert tool.parameter_schema["required"] == ["id"]
    assert tool.source.module == CatalogToolSource
  end

  test "executes the reviewed generated Action with current Connect context" do
    assert {:ok, source} = CatalogToolSource.new(Integration, pack())

    assert {:ok, [tool]} =
             ToolSource.load(%{jido_ai_tool_sources: [source]})

    {context, lease} = context_and_lease()

    call = %{
      id: "call-1",
      name: tool.name,
      arguments: %{"id" => "item-1"}
    }

    assert {:ok, %{id: "item-1"}} =
             ToolSource.run(
               ToolSource.executor(tool),
               call,
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "rejects a tool when its reviewed fingerprint changed" do
    assert {:ok, {CatalogToolSource, config}} = CatalogToolSource.new(Integration, pack())

    changed_tools =
      Enum.map(config.tools, &Map.put(&1, :reviewed_fingerprint, "changed-fingerprint"))

    changed_source = {CatalogToolSource, %{config | tools: changed_tools}}

    assert {:ok, [tool]} =
             ToolSource.load(%{jido_ai_tool_sources: [changed_source]})

    {context, lease} = context_and_lease()

    assert {:error, %Connect.Error.ValidationError{reason: :reviewed_tool_changed}} =
             ToolSource.run(
               ToolSource.executor(tool),
               %{id: "call-1", name: tool.name, arguments: %{"id" => "item-1"}},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "rejects mutation tools until prepare and commit authorization is integrated" do
    mutation_pack =
      Pack.new!(%{
        id: :fixture_writer,
        allowed_tools: ["fixture.item.update"]
      })

    assert {:error,
            %Connect.Error.ValidationError{
              reason: :catalog_mutation_tool_not_enabled,
              subject: "ai_catalog_fixture:action:fixture.item.update"
            }} = CatalogToolSource.new(Integration, mutation_pack)
  end

  describe "source validation" do
    test "rejects reviewed items without a generated Jido Action" do
      pack = Pack.new!(%{id: :reader, allowed_tools: ["catalog.item.get"]})

      assert {:error,
              %Connect.Error.ValidationError{
                reason: :invalid_catalog_tool,
                subject: "catalog:action:catalog.item.get",
                message: "Catalog item cannot become a Jido AI tool"
              }} = CatalogToolSource.new(CatalogFixtures.Integration, pack)
    end

    test "rejects tools whose generated names collide across integrations" do
      pack =
        Pack.new!(%{
          id: :reader,
          allowed_tools: [
            "ai_catalog_fixture:action:fixture.item.get",
            "ai_catalog_twin:action:fixture.item.get"
          ]
        })

      assert {:error,
              %Connect.Error.ValidationError{
                reason: :duplicate_catalog_tool_names,
                details: %{names: ["fixture_item_get"]}
              }} = CatalogToolSource.new([Integration, TwinIntegration], pack)
    end

    test "list_tools rejects configuration without a tool list" do
      assert {:error,
              %Connect.Error.ValidationError{
                reason: :invalid_catalog_tool_source,
                subject: %{tools: :none}
              }} = CatalogToolSource.list_tools(%{tools: :none}, %{})
    end

    test "list_tools returns portable definitions from the stored snapshots" do
      assert {:ok, {CatalogToolSource, config}} = CatalogToolSource.new(Integration, pack())

      assert {:ok,
              [
                %{
                  name: "fixture_item_get",
                  description: "Get one item.",
                  strict: true,
                  parameter_schema: %{"required" => ["id"]}
                }
              ]} = CatalogToolSource.list_tools(config, %{})

      assert config.modules == [Integration]
      assert config.pack.id == "fixture_reader"
    end
  end

  describe "run_tool/3 validation" do
    setup do
      {:ok, {CatalogToolSource, config}} = CatalogToolSource.new(Integration, pack())
      %{config: config}
    end

    test "rejects malformed tool calls", %{config: config} do
      call = %{name: :fixture_item_get, arguments: %{}}

      assert {:error,
              %Connect.Error.ValidationError{reason: :invalid_catalog_tool_call, subject: ^call}} =
               CatalogToolSource.run_tool(call, config, %{})
    end

    test "rejects tool names outside the source", %{config: config} do
      assert {:error, %Connect.Error.ValidationError{reason: :unknown_tool, subject: "other"}} =
               CatalogToolSource.run_tool(%{name: "other", arguments: %{}}, config, %{})
    end

    test "rejects a snapshot whose reviewed item is no longer in the pack", %{config: config} do
      tools = Enum.map(config.tools, &Map.put(&1, :ref, "ai_catalog_fixture:action:gone"))

      assert {:error,
              %Connect.Error.ValidationError{
                reason: :reviewed_tool_missing,
                subject: "ai_catalog_fixture:action:gone"
              }} =
               CatalogToolSource.run_tool(
                 %{name: "fixture_item_get", arguments: %{"id" => "item-1"}},
                 %{config | tools: tools},
                 %{}
               )
    end
  end

  defp pack do
    Pack.new!(%{
      id: :fixture_reader,
      allowed_tools: ["fixture.item.get"]
    })
  end

  defp context_and_lease do
    connection =
      Connect.Connection.new!(%{
        id: "conn-1",
        provider: :ai_catalog_fixture,
        profile: :user,
        tenant_id: "tenant-1",
        owner_type: :app_user,
        owner_id: "user-1",
        status: :connected,
        scopes: ["read"]
      })

    context =
      Connect.Context.new!(%{
        tenant_id: "tenant-1",
        actor: %{id: "user-1", type: :app_user},
        connection: connection
      })

    lease =
      Connect.CredentialLease.from_connection!(connection, %{api_key: "secret"},
        expires_at: DateTime.add(DateTime.utc_now(), 60, :second)
      )

    {context, lease}
  end
end
