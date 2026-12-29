defmodule Jido.Connect.CatalogTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog
  alias Jido.Connect.Catalog.Actions.{CallTool, DescribeTool, SearchTools}
  alias Jido.Connect.CatalogFixtures
  alias Jido.Plugin.Normalizer

  defmodule PreferActionRanker do
    def rank(_query, candidates) do
      Process.put(:catalog_ranker_candidates, candidates)

      [
        %{provider: :catalog, id: "catalog.item.get", reason: "prefer action"},
        %{provider: :catalog, id: "missing"},
        "missing.provider.tool"
      ]
    end
  end

  defmodule ExplodingRanker do
    def rank(_query, _candidates), do: raise("ranker exploded")
  end

  defmodule AllowPolicy do
    def authorize(_operation, _input, _context, _connection), do: :ok
  end

  defmodule Handler do
    def run(input, _context), do: {:ok, input}
  end

  defmodule HostCatalogSearch do
    use Jido.Action,
      name: "host_catalog_search",
      schema: Zoi.object(%{query: Zoi.string()}),
      output_schema: Zoi.object(%{workspace: Zoi.string(), catalog_results: Zoi.list(Zoi.any())})

    def run(params, %{agent_state: state} = context) do
      with {:ok, %{results: results}} <-
             SearchTools.run(params, context) do
        {:ok, %{state | catalog_results: results}}
      end
    end
  end

  defmodule CatalogHostAgent do
    use Jido.Agent,
      name: "connect_catalog_host",
      plugins: [{Jido.Connect.Catalog.Plugin, %{modules: [Jido.Connect.MCP]}}]

    state do
      schema(
        Jido.Joi.object(%{
          workspace: Jido.Joi.string(),
          catalog_results: Jido.Joi.list(Jido.Joi.any()) |> Jido.Joi.default([])
        })
      )
    end

    routes do
      signal_source("/host")
      route("connect.catalog.search", Jido.Connect.CatalogTest.HostCatalogSearch)
    end
  end

  test "host catalog route keeps domain state through Agent.cmd" do
    agent =
      CatalogHostAgent.instantiate!(
        id: "catalog-host-test",
        state: %{workspace: "tenant-1", catalog_results: []}
      )

    signal = Jido.Signal.new!("connect.catalog.search", %{query: "mcp.tools"}, source: "/host")

    assert {:ok, next_agent, []} = Jido.Agent.cmd(agent, signal)
    assert next_agent.state.workspace == "tenant-1"
    assert Enum.any?(next_agent.state.catalog_results, &(&1.tool.id == "mcp.tools.list"))
  end

  defmodule GeneratedIntegration do
    use Jido.Connect

    integration do
      id :generated_catalog
      name "Generated Catalog"
      category :test
    end

    catalog do
      package :jido_connect_generated_catalog
      tags [:generated_catalog_test]
      metadata %{version: "1.2.3"}
    end

    auth do
      api_key :user do
        default? true
        owner :app_user
        subject :user
        label "User API key"
        setup :api_key
        credential_fields [:api_key]
        lease_fields [:api_key]
        scopes ["read"]
        default_scopes ["read"]
      end
    end

    actions do
      action :get_item do
        id "generated.item.get"
        resource :item
        verb :get
        data_classification :workspace_metadata
        label "Get generated item"
        description "Fetch an item through a generated action."
        tags [:inventory, :read_model]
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
          field :id, :string
        end
      end
    end
  end

  defmodule MetadataPackageIntegration do
    use Jido.Connect

    integration do
      id :metadata_package
      name "Metadata Package"
      category :test
    end

    catalog do
      metadata %{package: "jido_connect", version: "9.9.9"}
    end

    auth do
      api_key :user do
        default? true
        owner :app_user
        subject :user
        label "User API key"
        credential_fields [:api_key]
      end
    end

    actions do
      action :get_item do
        id "metadata.item.get"
        resource :item
        verb :get
        data_classification :workspace_metadata
        label "Get metadata item"
        handler Handler
        effect :read
      end
    end
  end

  test "catalog entries derive host-facing metadata from specs" do
    entry = Catalog.entry(CatalogFixtures.Integration)
    manifest = Catalog.manifest(CatalogFixtures.Integration)

    assert %Catalog.Entry{
             id: :catalog,
             package: :jido_connect_catalog,
             version: "1.2.3",
             tags: [:catalog_test],
             policies: [%{id: :item_access}]
           } = entry

    assert Enum.any?(entry.capabilities, &(&1.feature == :oauth2))
    assert Enum.any?(entry.capabilities, &(&1.feature == :generated_jido_actions))
    assert Enum.any?(entry.capabilities, &(&1.feature == :polling))

    assert [
             %Catalog.AuthProfileSummary{
               id: :user,
               kind: :oauth2,
               credential_fields: [:access_token],
               lease_fields: [:access_token]
             }
           ] = entry.auth_profiles

    assert [
             %Catalog.Tool{
               id: "catalog.item.get",
               type: :action,
               tags: [:inventory, :read_model],
               resource: :item,
               verb: :get
             }
           ] =
             entry.actions

    assert [
             %Catalog.Tool{
               id: "catalog.item.created",
               type: :trigger,
               tags: [:inventory, :events],
               trigger_kind: :poll,
               resource: :item,
               verb: :watch
             }
           ] =
             entry.triggers

    assert [%Catalog.Entry{id: :catalog}] = Catalog.entries([CatalogFixtures.Integration])

    assert %Catalog.Manifest{
             id: :catalog,
             package: :jido_connect_catalog,
             version: "1.2.3",
             generated_modules: %{actions: [], sensors: [], plugin: nil}
           } = manifest
  end

  test "catalog entries normalize package metadata before deriving versions" do
    assert %Catalog.Entry{
             package: :jido_connect,
             version: "9.9.9"
           } = Catalog.entry(MetadataPackageIntegration)

    assert %Catalog.Manifest{
             package: :jido_connect,
             version: "9.9.9"
           } = MetadataPackageIntegration.jido_connect_manifest()

    assert [
             %Catalog.ToolEntry{
               id: "metadata.item.get",
               package: :jido_connect,
               package_version: "9.9.9"
             }
           ] = Catalog.tools(modules: [MetadataPackageIntegration])
  end

  test "catalog discovery searches and filters configured modules" do
    modules = [CatalogFixtures.Integration]

    assert [%Catalog.Entry{id: :catalog}] = Catalog.discover(modules: modules)
    assert [%Catalog.Entry{id: :catalog}] = Catalog.discover(modules: modules, query: "item")
    assert [%Catalog.Entry{id: :catalog}] = Catalog.discover(modules: modules, status: :available)

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, auth_kind: "oauth2")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, auth_profile: "user")

    assert [%Catalog.Entry{id: :catalog}] = Catalog.discover(modules: modules, scope: "read")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, package: "jido_connect_catalog")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, tag: "catalog_test")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, capability_kind: "auth")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, capability: "polling")

    assert [%Catalog.Entry{id: :catalog}] =
             Catalog.discover(modules: modules, tool: "catalog.item.get")

    assert [] = Catalog.discover(modules: modules, query: "missing")
    assert [] = Catalog.discover(modules: modules, status: "unknown_status")

    assert %{
             id: :catalog,
             module: "Jido.Connect.CatalogFixtures.Integration",
             version: "1.2.3",
             capabilities: [%{provider: :catalog} | _],
             policies: [%{id: :item_access}],
             actions: [%{id: "catalog.item.get", tags: [:inventory, :read_model]}]
           } = Catalog.discover(modules: modules) |> hd() |> Catalog.to_map()

    assert [
             %Catalog.ToolEntry{
               provider: :catalog,
               type: :action,
               id: "catalog.item.get",
               package_version: "1.2.3",
               tags: [:inventory, :read_model],
               auth_kinds: [:oauth2]
             },
             %Catalog.ToolEntry{
               provider: :catalog,
               type: :trigger,
               id: "catalog.item.created"
             }
           ] = Catalog.tools(modules: modules)

    assert [%Catalog.ToolEntry{id: "catalog.item.get"}] =
             Catalog.tools(modules: modules, type: :action)

    assert [%Catalog.ToolEntry{id: "catalog.item.get"}] =
             Catalog.tools(modules: modules, resource: :item, verb: :get)

    assert [%Catalog.ToolEntry{id: "catalog.item.created"}] =
             Catalog.tools(modules: modules, query: "created")

    assert [%Catalog.ToolEntry{id: "catalog.item.get"}] =
             Catalog.tools(modules: modules, tool_tag: :read_model)

    assert [%Catalog.ToolEntry{id: "catalog.item.get"}] =
             Catalog.tools(modules: modules, tool: "catalog.item.get")

    assert [
             %Catalog.ToolEntry{id: "catalog.item.get"},
             %Catalog.ToolEntry{id: "catalog.item.created"}
           ] = Catalog.tools(modules: modules, auth_kind: :oauth2)

    assert %{
             provider: :catalog,
             integration_module: "Jido.Connect.CatalogFixtures.Integration",
             package_version: "1.2.3",
             id: "catalog.item.get",
             tags: [:inventory, :read_model],
             auth_kinds: [:oauth2],
             policies: [:item_access],
             resource: :item,
             verb: :get
           } = Catalog.tools(modules: modules, type: :action) |> hd() |> Catalog.to_map()
  end

  test "catalog discovery skips modules that fail while building entries" do
    modules = [
      CatalogFixtures.Integration,
      CatalogFixtures.RaisingIntegration,
      CatalogFixtures.InvalidIntegration,
      CatalogFixtures.MissingIntegrationCallback,
      Module.concat(__MODULE__, MissingIntegration)
    ]

    assert [%Catalog.Entry{id: :catalog}] = Catalog.discover(modules: modules)

    assert %Catalog.DiscoveryResult{
             entries: [%Catalog.Entry{id: :catalog}],
             diagnostics: diagnostics
           } = Catalog.discover_with_diagnostics(modules: modules)

    assert Enum.map(diagnostics, & &1.reason) == [
             :entry_failed,
             :entry_failed,
             :missing_integration_callback,
             :module_not_loaded
           ]

    assert Enum.any?(diagnostics, &(&1.module == CatalogFixtures.RaisingIntegration))
    assert Enum.any?(diagnostics, &(&1.module == CatalogFixtures.InvalidIntegration))
    assert Enum.any?(diagnostics, &(&1.module == CatalogFixtures.MissingIntegrationCallback))
    assert Enum.any?(diagnostics, &(&1.module == Module.concat(__MODULE__, MissingIntegration)))

    assert [
             %Catalog.ToolEntry{id: "catalog.item.get"},
             %Catalog.ToolEntry{id: "catalog.item.created"}
           ] = Catalog.tools(modules: [CatalogFixtures.Integration])
  end

  test "item diagnostics report a failure after a valid entry is built" do
    modules = [CatalogFixtures.Integration, CatalogFixtures.ProjectionFailureIntegration]

    assert [%Catalog.Entry{}, %Catalog.Entry{}] = Catalog.discover(modules: modules)

    assert %Catalog.ItemDiscoveryResult{
             items: [%Catalog.Item{provider: :catalog}, %Catalog.Item{provider: :catalog}],
             diagnostics: [%Catalog.Diagnostic{} = diagnostic]
           } = Catalog.items_with_diagnostics(modules: modules)

    assert diagnostic.module == CatalogFixtures.ProjectionFailureIntegration
    assert diagnostic.reason == :item_projection_failed
    assert is_map(diagnostic.details.error)
    assert Enum.map(Catalog.items(modules: modules), & &1.provider) == [:catalog, :catalog]
  end

  test "item discovery reads each integration spec once" do
    Process.delete(:catalog_integration_reads)

    assert %Catalog.ItemDiscoveryResult{items: [_action, _trigger], diagnostics: []} =
             Catalog.items_with_diagnostics(modules: [CatalogFixtures.CountingIntegration])

    assert Process.get(:catalog_integration_reads) == 1
  end

  test "tool availability evaluates connection scopes without a credential lease" do
    {context, _lease} = CatalogFixtures.context_and_lease()

    assert [
             %{tool: "catalog.item.get", state: :available, connection_id: "conn_catalog"},
             %{tool: "catalog.item.created", state: :available, connection_id: "conn_catalog"}
           ] =
             Catalog.tool_availability(
               modules: [CatalogFixtures.Integration],
               connection: context.connection,
               context: context,
               policy: AllowPolicy
             )

    missing_scope_connection = %{context.connection | scopes: []}

    assert [
             %{tool: "catalog.item.get", state: :missing_scopes, missing_scopes: ["read"]},
             %{tool: "catalog.item.created", state: :missing_scopes, missing_scopes: ["read"]}
           ] =
             Catalog.tool_availability(
               modules: [CatalogFixtures.Integration],
               connection: missing_scope_connection,
               context: %{context | connection: missing_scope_connection},
               policy: AllowPolicy
             )
  end

  test "tool availability reports missing connections and allow-list restrictions" do
    assert [
             %{tool: "catalog.item.get", state: :connection_required},
             %{tool: "catalog.item.created", state: :connection_required}
           ] = Catalog.tool_availability(modules: [CatalogFixtures.Integration])

    assert [
             %{tool: "catalog.item.get", state: :disabled_by_policy},
             %{tool: "catalog.item.created", state: :connection_required}
           ] =
             Catalog.tool_availability(
               modules: [CatalogFixtures.Integration],
               allowed_actions: []
             )

    assert [
             %{tool: "catalog.item.get", state: :connection_required},
             %{tool: "catalog.item.created", state: :disabled_by_policy}
           ] =
             Catalog.tool_availability(
               modules: [CatalogFixtures.Integration],
               allowed_triggers: []
             )
  end

  test "tool availability treats disconnected provider connections as unavailable" do
    {context, _lease} = CatalogFixtures.context_and_lease()
    disconnected = %{context.connection | status: :revoked}

    assert [
             %{
               tool: "catalog.item.get",
               state: :connection_required,
               connection_id: "conn_catalog"
             },
             %{
               tool: "catalog.item.created",
               state: :connection_required,
               connection_id: "conn_catalog"
             }
           ] =
             Catalog.tool_availability(
               modules: [CatalogFixtures.Integration],
               connection: disconnected
             )
  end

  test "ranked tool search prefers exact matches and combines with filters" do
    modules = [CatalogFixtures.Integration, CatalogFixtures.OtherIntegration]

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get", type: :action},
               score: score,
               matched_fields: matched_fields
             }
             | _
           ] = Catalog.search_tools("catalog.item.get", modules: modules)

    assert score >= 1_000
    assert :id in matched_fields

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               matched_fields: tag_fields
             }
           ] = Catalog.search_tools("read_model", modules: [CatalogFixtures.Integration])

    assert :tags in tag_fields

    assert [
             %Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{id: "catalog.item.created"}},
             %Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{id: "catalog.item.created"}}
           ] =
             Catalog.search_tools("item", modules: modules, type: :trigger)

    assert [%Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{provider: :other_catalog}}] =
             Catalog.search_tools("item",
               modules: modules,
               provider: :other_catalog,
               type: :action
             )

    assert [%Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{id: "catalog.item.get"}}] =
             Catalog.search_tools("inventory",
               modules: [CatalogFixtures.Integration],
               type: :action,
               tool_tag: :read_model
             )

    assert [] = Catalog.search_tools("missing", modules: modules)
  end

  test "catalog entry search includes auth lease field summaries" do
    entry =
      Catalog.Entry.new!(%{
        id: :lease_search,
        name: "Lease Search",
        module: __MODULE__,
        auth_profiles: [
          Catalog.AuthProfileSummary.new!(%{
            id: :user,
            kind: :oauth2,
            owner: :user,
            subject: :user,
            lease_fields: [:resolved_access_token]
          })
        ]
      })

    assert [^entry] = Catalog.search([entry], "resolved_access_token")
  end

  test "tool lookup resolves ids and provider-qualified references" do
    modules = [CatalogFixtures.Integration, CatalogFixtures.OtherIntegration]

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :ambiguous_tool}} =
             Catalog.lookup_tool("catalog.item.get", modules: modules)

    assert {:ok, %Catalog.ToolEntry{provider: :catalog, id: "catalog.item.get"}} =
             Catalog.lookup_tool({:catalog, "catalog.item.get"}, modules: modules)

    assert {:ok, %Catalog.ToolEntry{provider: :other_catalog, id: "catalog.item.get"}} =
             Catalog.lookup_tool("other_catalog.catalog.item.get", modules: modules)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :unknown_tool}} =
             Catalog.lookup_tool("missing.tool", modules: modules)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_tool_ref}} =
             Catalog.lookup_tool(%{bad: :ref}, modules: modules)
  end

  test "tool descriptors include provider, schema, auth, policy, and source metadata" do
    modules = [CatalogFixtures.Integration]

    assert {:ok,
            %Catalog.ToolDescriptor{
              tool: %Catalog.ToolEntry{
                id: "catalog.item.get",
                tags: [:inventory, :read_model],
                source: :curated
              },
              provider: %{id: :catalog, package: :jido_connect_catalog, version: "1.2.3"},
              input: [%{name: :id}],
              output: [%{name: :id}],
              input_json_schema: %{
                "type" => "object",
                "additionalProperties" => false,
                "properties" => %{
                  "id" => %{"type" => "string", "minLength" => 2, "maxLength" => 64}
                }
              },
              output_json_schema: %{
                "type" => "object",
                "additionalProperties" => false
              },
              schema_digest: schema_digest,
              strict?: true,
              auth: [%{id: :user, kind: :oauth2, credential_fields: [:access_token]}],
              policies: [%{id: :item_access}],
              scopes: ["read"],
              source: :curated
            } = descriptor} =
             Catalog.describe_tool("catalog.item.get", modules: modules)

    assert %{
             tool: %{id: "catalog.item.get", tags: [:inventory, :read_model], source: :curated},
             provider: %{id: :catalog, version: "1.2.3"},
             input: [%{name: :id}],
             output: [%{name: :id}],
             input_json_schema: %{
               "type" => "object",
               "additionalProperties" => false
             },
             output_json_schema: %{
               "type" => "object",
               "additionalProperties" => false
             },
             schema_digest: ^schema_digest,
             strict?: true,
             auth: [
               %{id: :user, credential_fields: [:access_token], lease_fields: [:access_token]}
             ],
             policies: [%{id: :item_access}],
             source: :curated
           } = Catalog.to_map(descriptor)

    assert byte_size(schema_digest) == 64

    assert {:ok, %{schema_digest: ^schema_digest}} =
             Catalog.describe_tool("catalog.item.get", modules: modules)

    assert {:ok,
            %Catalog.ToolDescriptor{
              tool: %Catalog.ToolEntry{id: "catalog.item.created"},
              config: [%{name: :id}],
              signal: [%{name: :id}],
              config_json_schema: %{"type" => "object", "additionalProperties" => false},
              signal_json_schema: %{"type" => "object", "additionalProperties" => false},
              strict?: true
            }} = Catalog.describe_tool("catalog.item.created", modules: modules)
  end

  test "call_tool invokes actions and rejects triggers through the catalog boundary" do
    modules = [CatalogFixtures.Integration]
    {context, lease} = CatalogFixtures.context_and_lease()

    assert {:ok, %{id: "item_1"}} =
             Catalog.call_tool("catalog.item.get", %{id: "item_1"},
               modules: modules,
               context: context,
               credential_lease: lease,
               policy: AllowPolicy
             )

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :trigger_not_callable}} =
             Catalog.call_tool("catalog.item.created", %{id: "item_1"},
               modules: modules,
               context: context,
               credential_lease: lease
             )

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_tool_invocation}} =
             Catalog.call_tool("catalog.item.get", [:bad_input], modules: modules)
  end

  test "catalog packs restrict search, describe, and call" do
    modules = [CatalogFixtures.Integration]

    pack =
      Catalog.Pack.new!(%{
        id: :items,
        filters: %{type: :action},
        allowed_tools: ["catalog.item.get"]
      })

    {context, lease} = CatalogFixtures.context_and_lease()

    assert [%Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{id: "catalog.item.get"}}] =
             Catalog.search_tools("item", modules: modules, pack: pack)

    assert {:ok, %Catalog.ToolDescriptor{tool: %Catalog.ToolEntry{id: "catalog.item.get"}}} =
             Catalog.describe_tool("catalog.item.get",
               modules: modules,
               pack: :items,
               packs: [pack]
             )

    assert {:ok, %{id: "item_1"}} =
             Catalog.call_tool("catalog.item.get", %{id: "item_1"},
               modules: modules,
               pack: :items,
               packs: [pack],
               context: context,
               credential_lease: lease,
               policy: AllowPolicy
             )

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :unknown_tool}} =
             Catalog.describe_tool("catalog.item.created", modules: modules, pack: pack)

    allow_list_pack = Catalog.Pack.new!(%{id: :only_get, allowed_tools: ["catalog.item.get"]})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :tool_not_in_pack}} =
             Catalog.describe_tool("catalog.item.created",
               modules: modules,
               pack: allow_list_pack
             )

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :unknown_pack}} =
             Catalog.describe_tool("catalog.item.get",
               modules: modules,
               pack: :missing,
               packs: [pack]
             )
  end

  test "catalog actions normalize inputs and delegate to core catalog APIs" do
    modules = [CatalogFixtures.Integration]
    {context, lease} = CatalogFixtures.context_and_lease()

    pack =
      Catalog.Pack.new!(%{
        id: "actions",
        filters: %{type: :action},
        allowed_tools: ["catalog.item.get"]
      })

    action_context = %{
      config: %{modules: modules, packs: [pack]},
      context: context,
      credential_lease: lease,
      policy: AllowPolicy
    }

    assert {:ok, %{results: [%{tool: %{id: "catalog.item.get"}}]}} =
             SearchTools.run(
               %{
                 "query" => "item",
                 "filters" => %{"type" => "action", "tool_tag" => "read_model"},
                 "limit" => "1",
                 "pack" => "actions"
               },
               action_context
             )

    assert {:ok, %{descriptor: %{tool: %{id: "catalog.item.get"}}}} =
             DescribeTool.run(%{"tool_id" => "catalog.item.get"}, action_context)

    assert {:ok, %{result: %{id: "item_1"}}} =
             CallTool.run(
               %{"tool_id" => "catalog.item.get", "input" => %{"id" => "item_1"}},
               action_context
             )

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :trigger_not_callable}} =
             CallTool.run(%{"tool_id" => "catalog.item.created", "input" => %{}}, action_context)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_filters}} =
             SearchTools.run(%{"query" => "item", "filters" => "bad"}, action_context)
  end

  test "catalog action filters cannot replace host runtime options" do
    alias Jido.Connect.Catalog.Input

    action_context = %{policy: AllowPolicy, config: %{modules: [CatalogFixtures.Integration]}}
    params = %{tool_id: "catalog.item.get", input: %{id: "item_1"}}

    for filters <- [%{policy: nil}, %{"policy" => nil}, [policy: nil], %{unknown: true}] do
      assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_filters}} =
               Input.call_params(Map.put(params, :filters, filters), action_context)
    end

    assert {:ok, "catalog.item.get", %{id: "item_1"}, opts} =
             Input.call_params(Map.put(params, :filters, %{"type" => :action}), action_context)

    assert Keyword.fetch!(opts, :policy) == AllowPolicy
    assert Keyword.fetch!(opts, :type) == :action
  end

  test "catalog actions forward trusted provider client and timeout controls" do
    alias Jido.Connect.Catalog.Input

    action_context = %{
      config: %{modules: [CatalogFixtures.Integration]},
      provider_client: __MODULE__,
      request_timeout_ms: 5_432
    }

    assert {:ok, "catalog.item.get", %{id: "item_1"}, opts} =
             Input.call_params(
               %{tool_id: "catalog.item.get", input: %{id: "item_1"}},
               action_context
             )

    assert Keyword.fetch!(opts, :provider_client) == __MODULE__
    assert Keyword.fetch!(opts, :request_timeout_ms) == 5_432

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_filters}} =
             Input.call_params(
               %{
                 tool_id: "catalog.item.get",
                 input: %{id: "item_1"},
                 filters: %{provider_client: __MODULE__}
               },
               action_context
             )
  end

  test "catalog actions validate and execute through Jido Action v3" do
    modules = [CatalogFixtures.Integration]

    action_context = %{
      config: %{modules: modules},
      policy: AllowPolicy
    }

    assert {:ok, %{limit: 1, query: "catalog.item.get"}} =
             SearchTools.validate_params(%{"query" => "catalog.item.get", "limit" => 1})

    assert {:ok, %{results: [%{tool: %{id: "catalog.item.get"}} | _rest]}} =
             Jido.Exec.run(
               SearchTools,
               %{"query" => "catalog.item.get", "limit" => 1},
               action_context
             )
  end

  test "catalog plugin exposes exactly search, describe, and call actions" do
    spec = Catalog.Plugin.plugin_spec(%{modules: [CatalogFixtures.Integration]})

    assert spec.actions == [SearchTools, DescribeTool, CallTool]

    assert Catalog.Plugin.signal_routes(%{}) == [
             {"connect.catalog.search", SearchTools},
             {"connect.catalog.describe", DescribeTool},
             {"connect.catalog.call", CallTool}
           ]
  end

  test "catalog plugin supplies configuration through the v3 preparation contract" do
    assert {:ok,
            [
              %Jido.Plugin.Spec{
                manifest: %Jido.Plugin.Manifest{module: Catalog.Plugin, agent: Catalog.Plugin}
              }
            ]} =
             Normalizer.normalize_all([
               {Catalog.Plugin, modules: [CatalogFixtures.Integration]}
             ])

    preparation = %Jido.Agent.Plugin.Preparation{
      plugin: Catalog.Plugin,
      agent_id: "catalog-preparation-test",
      agent_module: __MODULE__,
      agent_state: %{},
      plugin_state: nil,
      route_candidates: [],
      signal: Jido.Signal.new!("connect.catalog.search", %{}, source: "/test")
    }

    assert {:ok, prepared} =
             Catalog.Plugin.prepare(preparation, modules: [CatalogFixtures.Integration])

    assert prepared == %{modules: [CatalogFixtures.Integration]}

    context = %{
      request_id: "request-1",
      plugin_inputs: %{Catalog.Plugin => %Jido.Plugin.Input{prepared: prepared}}
    }

    assert {:ok, %{results: [_ | _]}} =
             Jido.Exec.run(SearchTools, %{}, context, timeout: 5_000)

    custom = Map.put(context, :catalog_config, %{modules: []})
    assert {:ok, %{results: []}} = Jido.Exec.run(SearchTools, %{}, custom)

    unrelated = %{preparation | signal: Jido.Signal.new!("other.event", %{}, source: "/test")}
    assert {:ok, %{}} = Catalog.Plugin.prepare(unrelated, modules: [])

    agent =
      CatalogHostAgent.instantiate!(
        id: "catalog-preparation-test",
        state: %{workspace: "tenant-1", catalog_results: []}
      )

    signal =
      Jido.Signal.new!("connect.catalog.search", %{query: "mcp.tools"}, source: "/host")

    assert {:ok, next, []} = Jido.Agent.cmd(agent, signal)
    assert [_ | _] = next.state.catalog_results
  end

  test "canonical items include stable refs and complete operation metadata" do
    modules = [CatalogFixtures.Integration]

    assert [
             %Catalog.Item{
               ref: "catalog:action:catalog.item.get",
               provider: :catalog,
               type: :action,
               id: "catalog.item.get",
               input: [%Jido.Connect.Field{name: :id}],
               policies: [%Jido.Connect.PolicyRequirement{id: :item_access}],
               auth: [%Catalog.AuthProfileSummary{id: :user, kind: :oauth2}],
               schema_digest: digest,
               strict?: true
             }
           ] = Catalog.items(modules: modules, type: :action)

    assert is_binary(digest)

    assert %{
             ref: "catalog:action:catalog.item.get",
             provider: :catalog,
             type: :action,
             id: "catalog.item.get",
             policies: [%{id: :item_access}],
             input_json_schema: %{"type" => "object"}
           } =
             Catalog.items(modules: modules, type: :action)
             |> hd()
             |> Catalog.to_map()
  end

  test "canonical item lookup, search, describe, and call use one projection" do
    modules = [CatalogFixtures.Integration]
    ref = "catalog:action:catalog.item.get"
    {context, lease} = CatalogFixtures.context_and_lease()

    assert {:ok, %Catalog.Item{ref: ^ref} = by_ref} = Catalog.lookup_item(ref, modules: modules)

    assert {:ok, %Catalog.Item{ref: ^ref}} =
             Catalog.lookup_item({:catalog, :action, "catalog.item.get"}, modules: modules)

    assert {:ok, %Catalog.Item{ref: ^ref}} =
             Catalog.lookup_item("catalog.catalog.item.get", modules: modules)

    assert {:ok, ^by_ref} = Catalog.describe_item(ref, modules: modules)

    assert [
             %Catalog.ItemSearchResult{
               item: %Catalog.Item{ref: ^ref},
               matched_fields: matched_fields
             }
           ] = Catalog.search_items(ref, modules: modules)

    assert :ref in matched_fields

    assert {:ok, %{id: "item_1"}} =
             Catalog.call_item(ref, %{id: "item_1"},
               modules: modules,
               context: context,
               credential_lease: lease,
               policy: AllowPolicy
             )

    assert {:ok, %Catalog.ToolEntry{id: "catalog.item.get"}} =
             Catalog.lookup_tool(by_ref |> Catalog.ToolEntry.from_item(), modules: modules)

    legacy_ref = Catalog.ToolEntry.from_item(by_ref)

    assert {:ok, %Catalog.ToolDescriptor{tool: %Catalog.ToolEntry{id: "catalog.item.get"}}} =
             Catalog.describe_tool(legacy_ref, modules: modules)

    assert {:ok, %{id: "item_1"}} =
             Catalog.call_tool(legacy_ref, %{id: "item_1"},
               modules: modules,
               context: context,
               credential_lease: lease,
               policy: AllowPolicy
             )
  end

  test "ranker extension reorders valid candidates and receives sanitized metadata only" do
    modules = [CatalogFixtures.Integration]

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               metadata: %{ranker: %{rank: 1, reason: "prefer action"}}
             },
             %Catalog.ToolSearchResult{tool: %Catalog.ToolEntry{id: "catalog.item.created"}}
           ] = Catalog.search_tools("item", modules: modules, ranker: PreferActionRanker)

    assert [%{"tool" => candidate, "score" => _, "matched_fields" => _} | _] =
             Process.get(:catalog_ranker_candidates)

    assert candidate["id"] in ["catalog.item.get", "catalog.item.created"]
    refute Map.has_key?(candidate, :credentials)
    refute Map.has_key?(candidate, :credential_lease)
    refute Map.has_key?(candidate, "credentials")
    refute Map.has_key?(candidate, "credential_lease")
  end

  test "loads a ranker module before it checks the rank callback" do
    module = Module.concat(__MODULE__, "LazyRankerFixture")
    dir = Path.join(System.tmp_dir!(), "jido_ranker_#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)

    {:module, ^module, beam, _} =
      Module.create(
        module,
        quote do
          def rank(_query, _candidates),
            do: [%{provider: :catalog, id: "catalog.item.get", reason: "loaded"}]
        end,
        Macro.Env.location(__ENV__)
      )

    File.write!(Path.join(dir, "#{module}.beam"), beam)
    Code.prepend_path(dir)
    :code.purge(module)
    :code.delete(module)
    refute function_exported?(module, :rank, 2)

    on_exit(fn ->
      Code.delete_path(dir)
      :code.purge(module)
      :code.delete(module)
      File.rm_rf!(dir)
    end)

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               metadata: %{ranker: %{rank: 1, reason: "loaded"}}
             }
             | _
           ] =
             Catalog.search_tools("item",
               modules: [CatalogFixtures.Integration],
               ranker: module
             )
  end

  test "ranker receives every candidate as a map beyond the sanitizer list limit" do
    [first | _] = Catalog.search_tools("item", modules: [CatalogFixtures.Integration])
    results = List.duplicate(first, 60)
    observer = self()

    ranker = fn _query, candidates ->
      send(observer, {:ranker_candidates, candidates})
      []
    end

    assert length(Catalog.Ranker.apply(results, "item", ranker)) == 60
    assert_receive {:ranker_candidates, candidates}
    assert length(candidates) == 60
    assert Enum.all?(candidates, &is_map/1)
    assert Enum.all?(candidates, &is_map(&1["tool"]))
  end

  test "ranker failures fall back to deterministic results with diagnostic metadata" do
    modules = [CatalogFixtures.Integration]

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.created"},
               metadata: %{ranker: %{status: :fallback, error: %{type: :execution_error}}}
             },
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               metadata: %{ranker: %{status: :fallback, error: %{type: :execution_error}}}
             }
           ] = Catalog.search_tools("item", modules: modules, ranker: ExplodingRanker)
  end

  test "legacy tool lookup keeps all documented reference forms and errors" do
    alias Catalog.ToolLookup

    tools =
      Catalog.tools(modules: [CatalogFixtures.Integration, CatalogFixtures.OtherIntegration])

    action = Enum.find(tools, &(&1.provider == :catalog and &1.type == :action))

    assert {:ok, ^action} = ToolLookup.lookup(tools, action)
    assert {:ok, ^action} = ToolLookup.lookup(tools, {:catalog, "catalog.item.get"})
    assert {:ok, ^action} = ToolLookup.lookup(tools, "catalog.catalog.item.get")

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :ambiguous_tool}} =
             ToolLookup.lookup(tools, "catalog.item.get")

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :unknown_tool}} =
             ToolLookup.lookup(tools, "missing")

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_tool_ref}} =
             ToolLookup.lookup(tools, %{invalid: true})

    assert ToolLookup.key(action) == {"catalog", "catalog.item.get"}
    assert ToolLookup.provider_key(" catalog ") == "catalog"
    assert ToolLookup.tool_id_key(:item) == "item"
  end

  test "legacy tool search covers plain and ranked compatibility results" do
    alias Catalog.Search

    tools = Catalog.tools(modules: [CatalogFixtures.Integration])

    assert Search.tools(tools, nil) == tools
    assert [%Catalog.ToolEntry{type: :action}] = Search.tools(tools, "read_model")
    assert [] = Search.tools(tools, "not present")

    assert Enum.map(Search.ranked_tools(tools, nil), & &1.score) == [0, 0]

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               matched_fields: fields
             }
           ] = Search.ranked_tools(tools, "catalog.item.get")

    assert :id in fields

    assert [
             %Catalog.ToolSearchResult{
               tool: %Catalog.ToolEntry{id: "catalog.item.get"},
               matched_fields: phrase_fields
             }
           ] = Search.ranked_tools(tools, "get item")

    assert :label in phrase_fields
    assert [] = Search.ranked_tools(tools, "missing terms")
  end

  test "pack serialization preserves tuple tool references as stable strings" do
    pack =
      Catalog.Pack.new!(%{
        id: :catalog_reader,
        allowed_tools: [{:catalog, "catalog.item.get"}]
      })

    serialized = Catalog.to_map(pack)
    assert serialized.allowed_tools == ["catalog.catalog.item.get"]
    assert Jason.decode!(Jason.encode!(serialized))["allowed_tools"] == serialized.allowed_tools
    assert {:ok, normalized} = Catalog.Pack.resolve_exact(serialized)
    assert normalized.allowed_tools == serialized.allowed_tools
  end

  test "catalog packs keep the legacy tool adapter safe and deterministic" do
    alias Catalog.{ItemSearchResult, Pack, ToolSearchResult}

    modules = [CatalogFixtures.Integration]
    tools = Catalog.tools(modules: modules)
    items = Catalog.items(modules: modules)
    action_tool = Enum.find(tools, &(&1.type == :action))
    trigger_tool = Enum.find(tools, &(&1.type == :trigger))
    action_item = Enum.find(items, &(&1.type == :action))
    trigger_item = Enum.find(items, &(&1.type == :trigger))

    assert %Zoi.Types.Struct{} = Pack.schema()
    assert {:error, _errors} = Pack.new(%{})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_reviewed_pack}} =
             Pack.resolve_exact(:missing)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_pack}} =
             Pack.resolve_exact(%{})

    {:ok, action_pack} =
      Pack.resolve_exact(%{
        id: :actions,
        filters: %{"type" => :action},
        allowed_tools: [{:catalog, "catalog.item.get"}],
        metadata: %{owner: "test"}
      })

    assert Pack.reviewed_provenance(action_pack) == %{
             id: "actions",
             label: nil,
             description: nil,
             filters: %{type: :action},
             allowed_tools: ["catalog.catalog.item.get"]
           }

    assert :ok = Pack.validate_reviewed_tools(action_pack, tools)
    assert :ok = Pack.validate_reviewed_items(action_pack, items)

    {:ok, trigger_pack} =
      Pack.resolve_exact(%{id: :triggers, allowed_tools: [trigger_item.ref]})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :trigger_not_executable}} =
             Pack.validate_reviewed_items(trigger_pack, items)

    {:ok, legacy_trigger_pack} =
      Pack.resolve_exact(%{id: :legacy_triggers, allowed_tools: [trigger_tool]})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :trigger_not_executable}} =
             Pack.validate_reviewed_tools(legacy_trigger_pack, tools)

    ambiguous_tools =
      Catalog.tools(modules: [CatalogFixtures.Integration, CatalogFixtures.OtherIntegration])

    {:ok, ambiguous_pack} =
      Pack.resolve_exact(%{id: :ambiguous, allowed_tools: ["catalog.item.get"]})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :ambiguous_pack_action}} =
             Pack.validate_reviewed_tools(ambiguous_pack, ambiguous_tools)

    {:ok, missing_pack} = Pack.resolve_exact(%{id: :missing, allowed_tools: ["missing"]})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :pack_action_missing}} =
             Pack.validate_reviewed_tools(missing_pack, tools)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :pack_action_missing}} =
             Pack.validate_reviewed_items(missing_pack, items)

    assert {:ok, nil} = Pack.resolve(nil, [])
    assert {:ok, nil} = Pack.resolve("", [])
    assert {:ok, ^action_pack} = Pack.resolve(action_pack, [])
    assert {:ok, %Pack{id: "inline"}} = Pack.resolve(%{id: :inline}, [])
    assert {:ok, %Pack{id: "mapped"}} = Pack.resolve(:mapped, packs: %{mapped: []})

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :unknown_pack}} =
             Pack.resolve(:unknown, packs: [action_pack])

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_packs}} =
             Pack.resolve(:bad, packs: :bad)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :invalid_pack}} =
             Pack.resolve(:bad, packs: [:bad])

    assert Pack.apply_filters([pack: :actions, packs: []], action_pack) == [
             type: :action
           ]

    assert Pack.apply_filters([provider: :catalog], nil) == [provider: :catalog]
    assert Pack.filter_tools(tools, nil) == tools
    assert Pack.filter_items(items, nil) == items
    assert Pack.filter_search_results([], nil) == []

    empty_pack = Pack.new!(%{id: :all})
    assert Pack.filter_tools(tools, empty_pack) == tools
    assert Pack.filter_items(items, empty_pack) == items

    assert Pack.filter_tools(tools, action_pack) == [action_tool]
    assert Pack.filter_items(items, action_pack) == [action_item]

    tool_results = [
      ToolSearchResult.new!(%{tool: action_tool}),
      ToolSearchResult.new!(%{tool: trigger_tool})
    ]

    item_results = [
      ItemSearchResult.new!(%{item: action_item}),
      ItemSearchResult.new!(%{item: trigger_item})
    ]

    assert [%ToolSearchResult{tool: ^action_tool}] =
             Pack.filter_search_results(tool_results, action_pack)

    assert [%ItemSearchResult{item: ^action_item}] =
             Pack.filter_search_results(item_results, action_pack)

    assert :ok = Pack.require_tool_allowed(nil, action_tool)
    assert :ok = Pack.require_tool_allowed(action_pack, action_tool)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :tool_not_in_pack}} =
             Pack.require_tool_allowed(action_pack, trigger_tool)

    assert :ok = Pack.require_item_allowed(nil, action_item)
    assert :ok = Pack.require_item_allowed(action_pack, action_item)

    assert {:error, %Jido.Connect.Error.ValidationError{reason: :item_not_in_pack}} =
             Pack.require_item_allowed(action_pack, trigger_item)
  end
end

# Sets the configured catalog modules, which every catalog test reads.
defmodule Jido.Connect.CatalogConfigTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.Catalog
  alias Jido.Connect.CatalogFixtures

  test "catalog discovery includes app-registered provider modules" do
    previous_modules = Application.get_env(:jido_connect, :catalog_modules)
    previous_providers = Application.get_env(:jido_connect, :jido_connect_providers)

    Application.put_env(:jido_connect, :catalog_modules, [])
    Application.put_env(:jido_connect, :jido_connect_providers, [CatalogFixtures.Integration])

    on_exit(fn ->
      restore_env(:catalog_modules, previous_modules)
      restore_env(:jido_connect_providers, previous_providers)
    end)

    assert CatalogFixtures.Integration in Catalog.configured_modules()
    assert CatalogFixtures.Integration in Catalog.registered_modules()
    assert Enum.any?(Catalog.discover(), &(&1.id == :catalog))
  end

  defp restore_env(key, nil), do: Application.delete_env(:jido_connect, key)
  defp restore_env(key, value), do: Application.put_env(:jido_connect, key, value)
end
