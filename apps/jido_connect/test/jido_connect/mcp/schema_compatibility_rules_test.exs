defmodule Jido.Connect.MCP.SchemaCompatibilityRulesTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.MCP.SchemaCompatibility

  describe "unsupported input" do
    test "rejects non-map schemas" do
      refute SchemaCompatibility.compatible?(%{"type" => "object"}, nil)
      refute SchemaCompatibility.compatible?("object", %{"type" => "object"})
    end

    test "rejects unsupported keywords, non-schema items, and non-string keys" do
      refute SchemaCompatibility.compatible?(%{"type" => "object"}, %{"oneOf" => []})
      refute SchemaCompatibility.compatible?(%{"items" => "string"}, %{"items" => "string"})
      refute SchemaCompatibility.compatible?(%{1 => "x"}, %{})
      refute SchemaCompatibility.compatible?(%{"properties" => []}, %{"properties" => []})
    end

    test "accepts atom keyword keys" do
      assert SchemaCompatibility.compatible?(%{type: "string"}, %{type: "string"})
    end
  end

  describe "types" do
    test "an untyped required schema rejects a typed provider schema" do
      assert SchemaCompatibility.compatible?(%{}, %{})
      refute SchemaCompatibility.compatible?(%{}, %{"type" => "string"})
    end

    test "an untyped provider schema accepts a typed requirement" do
      assert SchemaCompatibility.compatible?(%{"type" => "string"}, %{})
    end

    test "a changed type is rejected" do
      refute SchemaCompatibility.compatible?(%{"type" => "string"}, %{"type" => "integer"})
    end
  end

  describe "required fields and properties" do
    test "rejects a non-list required value" do
      refute SchemaCompatibility.compatible?(%{"required" => "a"}, %{"required" => ["a"]})
    end

    test "a closed requirement accepts any provider additional properties" do
      assert SchemaCompatibility.compatible?(
               %{"type" => "object", "additionalProperties" => false},
               %{"type" => "object", "additionalProperties" => false}
             )
    end

    test "compares additional property schemas" do
      required = %{"type" => "object", "additionalProperties" => %{"type" => "string"}}

      assert SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => %{"type" => "string"}
             })

      refute SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => %{"type" => "integer"}
             })

      refute SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => false
             })
    end

    test "a missing property must be allowed by the provider's additional properties" do
      required = %{
        "type" => "object",
        "properties" => %{"name" => %{"type" => "string"}},
        "additionalProperties" => false
      }

      assert SchemaCompatibility.compatible?(required, %{"type" => "object"})

      refute SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => false
             })

      assert SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => %{"type" => "string"}
             })

      refute SchemaCompatibility.compatible?(required, %{
               "type" => "object",
               "additionalProperties" => %{"type" => "integer"}
             })
    end

    test "matches property names across atom and string keys" do
      assert SchemaCompatibility.compatible?(
               %{"properties" => %{name: %{"type" => "string"}}},
               %{"properties" => %{"name" => %{"type" => "string"}}}
             )
    end
  end

  describe "items" do
    test "compares array item schemas" do
      required = %{"type" => "array", "items" => %{"type" => "string"}}

      assert SchemaCompatibility.compatible?(required, %{"type" => "array"})

      assert SchemaCompatibility.compatible?(required, %{
               "type" => "array",
               "items" => %{"type" => "string"}
             })

      refute SchemaCompatibility.compatible?(required, %{
               "type" => "array",
               "items" => %{"type" => "integer"}
             })

      refute SchemaCompatibility.compatible?(%{"type" => "array"}, %{
               "type" => "array",
               "items" => %{"type" => "string"}
             })
    end
  end

  describe "values" do
    test "an unrestricted requirement rejects a restricted provider" do
      refute SchemaCompatibility.compatible?(%{"type" => "string"}, %{
               "type" => "string",
               "enum" => ["a"]
             })
    end

    test "a restricted requirement accepts an unrestricted provider" do
      assert SchemaCompatibility.compatible?(%{"type" => "string", "const" => "a"}, %{
               "type" => "string"
             })
    end
  end

  describe "bounds" do
    test "an unbounded requirement rejects new lower and upper bounds" do
      refute SchemaCompatibility.compatible?(%{"type" => "integer"}, %{
               "type" => "integer",
               "minimum" => 1
             })

      refute SchemaCompatibility.compatible?(%{"type" => "integer"}, %{
               "type" => "integer",
               "maximum" => 1
             })
    end

    test "rejects non-numeric bounds" do
      refute SchemaCompatibility.compatible?(%{"minimum" => "1"}, %{"minimum" => "1"})
      refute SchemaCompatibility.compatible?(%{"maximum" => "1"}, %{"maximum" => "1"})
    end

    test "an unbounded provider accepts required bounds" do
      assert SchemaCompatibility.compatible?(%{"minItems" => 1, "maxItems" => 3}, %{})
    end
  end

  describe "exact constraints" do
    test "pattern, format, and multipleOf must match exactly" do
      assert SchemaCompatibility.compatible?(%{"pattern" => "^a"}, %{"pattern" => "^a"})
      assert SchemaCompatibility.compatible?(%{"format" => "email"}, %{})
      refute SchemaCompatibility.compatible?(%{}, %{"format" => "email"})
      refute SchemaCompatibility.compatible?(%{"multipleOf" => 2}, %{"multipleOf" => 4})
    end
  end

  describe "uniqueItems" do
    test "a provider may only require unique items when the requirement does" do
      refute SchemaCompatibility.compatible?(%{"type" => "array"}, %{
               "type" => "array",
               "uniqueItems" => true
             })

      assert SchemaCompatibility.compatible?(
               %{"type" => "array", "uniqueItems" => true},
               %{"type" => "array", "uniqueItems" => true}
             )
    end
  end

  describe "anyOf" do
    test "an unrestricted requirement rejects provider alternatives" do
      refute SchemaCompatibility.compatible?(%{}, %{"anyOf" => [%{"type" => "string"}]})
    end

    test "every required alternative must be accepted by a provider without anyOf" do
      required = %{"anyOf" => [%{"const" => "a"}, %{"const" => "b"}]}

      assert SchemaCompatibility.compatible?(required, %{})

      unique = %{"type" => "array", "uniqueItems" => true}
      assert SchemaCompatibility.compatible?(Map.put(unique, "anyOf", [unique]), unique)
      refute SchemaCompatibility.compatible?(Map.put(unique, "anyOf", [%{}]), unique)
    end

    test "rejects a non-list anyOf" do
      refute SchemaCompatibility.compatible?(%{"anyOf" => %{}}, %{"anyOf" => %{}})
    end
  end
end
