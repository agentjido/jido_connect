defmodule Jido.Connect.Catalog.InputTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog.Input
  alias Jido.Connect.CatalogFixtures.Integration
  alias Jido.Connect.Error.ValidationError

  @modules [Integration]

  describe "params shape" do
    test "rejects params that are not maps and reports their type" do
      for {params, type} <- [
            {"query", :string},
            {[], :list},
            {:params, :atom},
            {1, :integer},
            {1.0, :float},
            {{:params}, :unknown}
          ] do
        assert {:error,
                %ValidationError{
                  reason: :invalid_catalog_action_params,
                  subject: :search_params,
                  details: %{params_type: ^type}
                }} = Input.search_params(params, %{})
      end

      assert {:error, %ValidationError{subject: :describe_params}} =
               Input.describe_params("x", %{})

      assert {:error, %ValidationError{subject: :call_params}} = Input.call_params("x", %{})
    end
  end

  describe "search limits" do
    test "accepts blank, integer, and numeric string limits" do
      assert {:ok, "q", [], nil} = Input.search_params(%{query: "q", limit: ""}, %{})
      assert {:ok, "q", [], 0} = Input.search_params(%{query: "q", limit: 0}, %{})
      assert {:ok, "q", [], 3} = Input.search_params(%{query: "q", limit: "3"}, %{})
      assert {:ok, "", [], nil} = Input.search_params(%{}, %{})
    end

    test "rejects negative, partial, and non-numeric limits" do
      for limit <- ["abc", "3x", "-1", -1, 2.5, :ten] do
        assert {:error,
                %ValidationError{
                  reason: :invalid_limit,
                  subject: ^limit,
                  message: "Invalid catalog search limit"
                }} = Input.search_params(%{query: "q", limit: limit}, %{})
      end
    end
  end

  describe "filters" do
    test "treat nil and blank filters as no filters" do
      assert {:ok, "q", [], nil} = Input.search_params(%{query: "q", filters: nil}, %{})
      assert {:ok, "q", [], nil} = Input.search_params(%{query: "q", filters: ""}, %{})
    end

    test "reject list entries and keys that cannot be filter keys" do
      for filters <- [[:type], %{1 => :action}, [{"unknown", 1}]] do
        assert {:error, %ValidationError{reason: :invalid_filters}} =
                 Input.search_params(%{query: "q", filters: filters}, %{})
      end
    end

    test "merge direct filters, filter maps, and the pack name" do
      assert {:ok, "q", opts, nil} =
               Input.search_params(
                 %{
                   query: "q",
                   type: :action,
                   pack: "readers",
                   filters: [{"tool_tag", :read_model}]
                 },
                 %{}
               )

      assert Enum.sort(opts) == [pack: "readers", tool_tag: :read_model, type: :action]
    end
  end

  describe "tool references" do
    test "requires a tool id" do
      for params <- [%{}, %{tool_id: ""}, %{provider: "catalog"}] do
        assert {:error,
                %ValidationError{
                  reason: :invalid_tool_ref,
                  subject: ^params,
                  message: "Catalog tool id is required"
                }} = Input.describe_params(params, %{})
      end
    end

    test "pairs the provider with the tool id when a provider is present" do
      assert {:ok, {"catalog", "catalog.item.get"}, [provider: "catalog"]} =
               Input.describe_params(%{provider: "catalog", id: "catalog.item.get"}, %{})

      assert {:ok, "catalog.item.get", [provider: ""]} =
               Input.describe_params(%{provider: "", tool_id: "catalog.item.get"}, %{})
    end

    test "rejects call input that is not a map" do
      assert {:error,
              %ValidationError{
                reason: :invalid_tool_invocation,
                details: %{input_type: :list}
              }} = Input.call_params(%{tool_id: "catalog.item.get", input: [1]}, %{})
    end
  end

  describe "action context configuration" do
    test "reads catalog config from the plugin spec" do
      assert {:ok, "x", opts} =
               Input.describe_params(%{tool_id: "x"}, %{
                 plugin_spec: %{config: %{modules: @modules}}
               })

      assert opts == [modules: @modules]

      assert {:ok, "x", []} = Input.describe_params(%{tool_id: "x"}, %{plugin_spec: :none})
    end

    test "accepts keyword config and ignores config of other shapes" do
      assert {:ok, "x", [modules: @modules]} =
               Input.describe_params(%{tool_id: "x"}, %{catalog_config: [modules: @modules]})

      assert {:ok, "x", []} = Input.describe_params(%{tool_id: "x"}, %{config: "invalid"})
    end

    test "takes no runtime options from a non-map action context" do
      assert {:ok, "x", []} = Input.describe_params(%{tool_id: "x"}, nil)
    end
  end
end
