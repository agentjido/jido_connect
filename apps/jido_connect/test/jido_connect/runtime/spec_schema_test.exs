defmodule Jido.Connect.Runtime.SpecSchemaTest do
  use ExUnit.Case, async: true

  alias Jido.Connect
  alias Jido.Connect.Jido.ProjectionBuilder
  alias Jido.Connect.RuntimeFixtures

  test "generated action and sensor modules cannot collide" do
    action = RuntimeFixtures.action_attrs()

    actions = [
      Map.merge(action, %{name: :foo_bar, id: "demo.foo_bar"}),
      Map.merge(action, %{name: :foo__bar, id: "demo.foo__bar"})
    ]

    action_spec = RuntimeFixtures.build_spec(actions: actions, triggers: [])

    assert_raise Connect.Error.ValidationError, ~r/Duplicate generated action module/, fn ->
      ProjectionBuilder.build(RuntimeFixtures.Integration, action_spec)
    end

    trigger = RuntimeFixtures.trigger_attrs()

    triggers = [
      Map.merge(trigger, %{name: :foo_bar, id: "demo.foo_bar"}),
      Map.merge(trigger, %{name: :foo__bar, id: "demo.foo__bar"})
    ]

    trigger_spec = RuntimeFixtures.build_spec(actions: [], triggers: triggers)

    assert_raise Connect.Error.ValidationError, ~r/Duplicate generated sensor module/, fn ->
      ProjectionBuilder.build(RuntimeFixtures.Integration, trigger_spec)
    end

    valid_spec =
      RuntimeFixtures.build_spec(
        actions: [List.first(actions), Map.merge(action, %{name: :foo_baz, id: "demo.foo_baz"})],
        triggers: []
      )

    projection = ProjectionBuilder.build(RuntimeFixtures.Integration, valid_spec)
    assert length(Enum.uniq_by(projection.actions, & &1.module)) == 2
  end

  test "webhook verification requires a real kind even with other keys" do
    for verification <- [%{kind: :none, header: "x-signature"}, %{header: "x-signature"}] do
      trigger =
        RuntimeFixtures.trigger_attrs()
        |> Map.merge(%{kind: :webhook, verification: verification})

      assert_raise Connect.Error.ValidationError,
                   ~r/Webhook trigger must declare verification/,
                   fn ->
                     RuntimeFixtures.build_spec(actions: [], triggers: [trigger])
                   end
    end

    trigger =
      RuntimeFixtures.trigger_attrs()
      |> Map.merge(%{
        kind: :webhook,
        verification: %{kind: :hmac_sha256, header: "x-signature"}
      })

    assert %Connect.Spec{} = RuntimeFixtures.build_spec(actions: [], triggers: [trigger])
  end

  test "spec validation errors use the package taxonomy" do
    assert_raise Connect.Error.ValidationError, ~r/Unknown auth profile/, fn ->
      RuntimeFixtures.spec(%{action: %{auth_profile: :missing}})
    end

    assert_raise Connect.Error.ValidationError, ~r/Mutation action/, fn ->
      RuntimeFixtures.spec(%{action: %{mutation?: true, confirmation: :none}})
    end

    assert_raise Connect.Error.ValidationError, ~r/Poll trigger/, fn ->
      RuntimeFixtures.spec(%{trigger: %{checkpoint: nil}})
    end

    assert_raise Connect.Error.ValidationError, ~r/Unknown auth profile/, fn ->
      RuntimeFixtures.build_spec(
        triggers: [Map.merge(RuntimeFixtures.trigger_attrs(), %{auth_profile: :missing})]
      )
    end

    assert_raise Connect.Error.ValidationError, ~r/Duplicate action ids/, fn ->
      base = RuntimeFixtures.action_attrs()
      RuntimeFixtures.build_spec(actions: [base, Map.put(base, :name, :duplicate)])
    end

    assert_raise Connect.Error.ValidationError, ~r/Unknown verb/, fn ->
      RuntimeFixtures.spec(%{action: %{verb: :teleport}})
    end

    assert_raise Connect.Error.ValidationError, ~r/Unknown data_classification/, fn ->
      RuntimeFixtures.spec(%{action: %{data_classification: :secret_thoughts}})
    end

    assert_raise Connect.Error.ValidationError, ~r/Unsupported integration field type/, fn ->
      Connect.zoi_schema_from_fields([Connect.Field.new!(%{name: :bad, type: :unknown})])
    end
  end

  test "spec validation reports the auth profile, metadata, and policy at fault" do
    error =
      assert_raise Connect.Error.ValidationError, ~r/Unknown auth profile/, fn ->
        RuntimeFixtures.spec(%{action: %{auth_profile: :bot, auth_profiles: [:user]}})
      end

    assert error.reason == :unknown_auth_profile
    assert error.subject == :bot
    assert error.details == %{operation_id: "demo.repo.show"}

    error =
      assert_raise Connect.Error.ValidationError, ~r/Operation must declare resource/, fn ->
        RuntimeFixtures.spec(%{action: %{resource: nil}})
      end

    assert error.reason == :missing_operation_metadata
    assert error.details == %{field: :resource}

    error =
      assert_raise Connect.Error.ValidationError, ~r/Unknown policy/, fn ->
        RuntimeFixtures.spec(%{trigger: %{policies: [:missing_policy]}})
      end

    assert error.reason == :unknown_policy
    assert error.subject == :missing_policy
    assert error.details == %{operation_id: "demo.repo.changed"}
  end

  test "numeric and length constraints must match the field type" do
    for {attrs, constraint} <- [
          {%{type: :string, minimum: 1}, :minimum},
          {%{type: :string, maximum: 1}, :maximum},
          {%{type: :integer, max_length: 1}, :max_length}
        ] do
      error =
        assert_raise Connect.Error.ValidationError, ~r/Field constraint does not match/, fn ->
          Connect.zoi_schema_from_fields([Connect.Field.new!(Map.put(attrs, :name, :value))])
        end

      assert error.reason == :invalid_field_constraint
      assert error.details == %{constraint: constraint, type: attrs.type}
    end
  end

  test "any fields accept arbitrary values" do
    schema =
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :payload, type: :any, required?: true})
      ])

    assert {:ok, %{payload: {:tuple, 1}}} = Zoi.parse(schema, %{payload: {:tuple, 1}})
  end

  test "write risk requires a mutation declaration and confirmation" do
    assert_raise Connect.Error.ValidationError,
                 ~r/Write-risk action must declare mutation/,
                 fn ->
                   RuntimeFixtures.spec(%{action: %{risk: :external_write}})
                 end

    assert_raise Connect.Error.ValidationError,
                 ~r/Mutation action must declare confirmation policy/,
                 fn ->
                   RuntimeFixtures.spec(%{
                     action: %{risk: :external_write, mutation?: true, confirmation: :none}
                   })
                 end

    assert %Connect.Spec{} =
             RuntimeFixtures.spec(%{
               action: %{
                 risk: :external_write,
                 mutation?: true,
                 confirmation: :required_for_ai
               }
             })
  end

  test "duplicate field names cannot replace an earlier schema constraint" do
    fields = [
      Connect.Field.new!(%{name: :id, type: :string, required?: true}),
      Connect.Field.new!(%{name: :id, type: :integer})
    ]

    assert_raise Connect.Error.ValidationError, ~r/Duplicate field name/, fn ->
      Connect.zoi_schema_from_fields(fields)
    end

    assert_raise Connect.Error.ValidationError, ~r/Duplicate field name/, fn ->
      Connect.ActionSpec.new!(%{RuntimeFixtures.action_attrs() | input: fields})
    end

    assert {:error, %Connect.Error.ValidationError{reason: :duplicate_field_name}} =
             Connect.ActionSpec.new(%{RuntimeFixtures.action_attrs() | output: fields})

    assert_raise Connect.Error.ValidationError, ~r/Duplicate field name/, fn ->
      Connect.TriggerSpec.new!(%{RuntimeFixtures.trigger_attrs() | config: fields})
    end

    assert {:error, %Connect.Error.ValidationError{reason: :duplicate_field_name}} =
             Connect.TriggerSpec.new(%{RuntimeFixtures.trigger_attrs() | signal: fields})

    schema_attrs = %{id: :item, fields: fields, zoi_schema: Zoi.object(%{})}

    assert_raise Connect.Error.ValidationError, ~r/Duplicate field name/, fn ->
      Connect.NamedSchema.new!(schema_attrs)
    end

    assert {:error, %Connect.Error.ValidationError{reason: :duplicate_field_name}} =
             Connect.NamedSchema.new(schema_attrs)

    spec_attrs = %{
      id: :demo,
      name: "Demo",
      auth_profiles: [RuntimeFixtures.auth_profile()],
      actions: [Map.put(RuntimeFixtures.action_attrs(), :input, fields)]
    }

    assert_raise Connect.Error.ValidationError, ~r/Duplicate field name/, fn ->
      Connect.Spec.new!(spec_attrs)
    end
  end

  test "field schemas support defaults, enums, optional fields, and nested lists" do
    schema =
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{
          name: :state,
          type: :string,
          enum: ["open", "closed"],
          required?: true
        }),
        Connect.Field.new!(%{name: :limit, type: :integer, default: 100}),
        Connect.Field.new!(%{name: :active, type: :boolean}),
        Connect.Field.new!(%{name: :metadata, type: :map}),
        Connect.Field.new!(%{name: :labels, type: {:array, :string}, default: []})
      ])

    assert {:ok,
            %{
              state: "open",
              limit: 50,
              active: true,
              metadata: %{source: "test"},
              labels: ["bug"]
            }} =
             Zoi.parse(schema, %{
               state: "open",
               limit: 50,
               active: true,
               metadata: %{source: "test"},
               labels: ["bug"]
             })

    assert {:ok, %{state: "open", limit: 100, labels: []}} =
             Zoi.parse(schema, %{state: "open"})
  end

  test "enum values and defaults must match the field type and limits" do
    assert_raise Connect.Error.ValidationError, ~r/Invalid field enum value/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :count, type: :integer, enum: ["wrong"]})
      ])
    end

    assert_raise Connect.Error.ValidationError, ~r/Invalid field enum value/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :count, type: :integer, minimum: 2, enum: [1, 2]})
      ])
    end

    assert_raise Connect.Error.ValidationError, ~r/Invalid field default/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :count, type: :integer, default: "wrong"})
      ])
    end

    assert_raise Connect.Error.ValidationError, ~r/Invalid field default/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :count, type: :integer, maximum: 3, default: 4})
      ])
    end

    assert_raise Connect.Error.ValidationError, ~r/Invalid field default/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :count, type: :integer, enum: [2, 3], default: 1})
      ])
    end

    schema =
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{
          name: :count,
          type: :integer,
          minimum: 2,
          maximum: 3,
          enum: [2, 3],
          default: 2
        })
      ])

    assert {:ok, %{count: 2}} = Zoi.parse(schema, %{})
    assert {:ok, %{count: 3}} = Zoi.parse(schema, %{count: 3})
    assert {:error, _} = Zoi.parse(schema, %{count: 1})

    assert %{"properties" => %{"count" => %{"type" => "integer"}}} =
             Connect.Schema.to_json_schema(schema)
  end

  test "array enum values constrain each element" do
    field =
      Connect.Field.new!(%{
        name: :roles,
        type: {:array, :string},
        enum: ["read", "write"],
        default: ["read"]
      })

    schema = Connect.zoi_schema_from_fields([field])

    assert {:ok, %{roles: ["read"]}} = Zoi.parse(schema, %{})

    assert {:ok, %{roles: ["read", "write"]}} =
             Zoi.parse(schema, %{roles: ["read", "write"]})

    assert {:error, _} = Zoi.parse(schema, %{roles: ["admin"]})

    assert %{
             "properties" => %{
               "roles" => %{"type" => "array", "items" => %{"enum" => ["read", "write"]}}
             }
           } = Connect.Schema.to_json_schema(schema)

    assert_raise Connect.Error.ValidationError, ~r/Invalid field enum value/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :roles, type: {:array, :string}, enum: [3]})
      ])
    end

    assert_raise Connect.Error.ValidationError, ~r/Invalid field default/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{
          name: :roles,
          type: {:array, :string},
          enum: ["read"],
          default: ["admin"]
        })
      ])
    end
  end

  test "exported field schemas keep descriptions and examples" do
    fields = [
      Connect.Field.new!(%{
        name: :title,
        type: :string,
        required?: true,
        description: "Title to show",
        example: "Example title"
      }),
      Connect.Field.new!(%{
        name: :count,
        type: :integer,
        description: "Number of items",
        example: 0
      }),
      Connect.Field.new!(%{
        name: :roles,
        type: {:array, :string},
        enum: ["reader", "writer"],
        description: "Allowed roles",
        example: ["reader"]
      })
    ]

    schema = Connect.zoi_schema_from_fields(fields) |> Connect.Schema.to_json_schema()

    assert schema["properties"]["title"]["description"] == "Title to show"
    assert schema["properties"]["title"]["example"] == "Example title"
    assert schema["properties"]["count"]["description"] == "Number of items"
    assert schema["properties"]["count"]["example"] == 0
    assert schema["properties"]["roles"]["description"] == "Allowed roles"
    assert schema["properties"]["roles"]["example"] == ["reader"]

    overlay_field =
      Connect.Field.new!(%{
        name: :external,
        type: :string,
        description: "External ID",
        example: "ext-1",
        json_schema: %{"type" => "string", "pattern" => "^ext-"}
      })

    overlay_schema =
      [overlay_field]
      |> Connect.zoi_schema_from_fields()
      |> Connect.Schema.to_json_schema([overlay_field])

    assert overlay_schema["properties"]["external"] == %{
             "type" => "string",
             "pattern" => "^ext-",
             "description" => "External ID",
             "example" => "ext-1"
           }
  end

  test "numeric enum limits and JSON Schema types agree" do
    fields = [
      Connect.Field.new!(%{
        name: :count,
        type: :integer,
        minimum: 2,
        maximum: 3,
        enum: [2, 3]
      }),
      Connect.Field.new!(%{
        name: :ratio,
        type: :number,
        minimum: 1.0,
        maximum: 3.0,
        enum: [1.5, 2.5]
      })
    ]

    schema = Connect.zoi_schema_from_fields(fields)

    assert {:ok, %{count: 2, ratio: 1.5}} = Zoi.parse(schema, %{count: 2, ratio: 1.5})
    assert {:error, _} = Zoi.parse(schema, %{count: 1, ratio: 1.5})
    assert {:error, _} = Zoi.parse(schema, %{count: 2, ratio: 1.0})
    assert {:error, _} = Zoi.parse(schema, %{count: "2", ratio: 1.5})

    assert %{
             "properties" => %{
               "count" => %{
                 "type" => "integer",
                 "enum" => [2, 3],
                 "minimum" => 2,
                 "maximum" => 3
               },
               "ratio" => %{
                 "type" => "number",
                 "enum" => [1.5, 2.5],
                 "minimum" => 1.0,
                 "maximum" => 3.0
               }
             }
           } = Connect.Schema.to_json_schema(schema)
  end

  test "field schemas enforce common limits and emit strict JSON Schema" do
    schema =
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{
          name: :title,
          type: :string,
          required?: true,
          min_length: 3,
          max_length: 20
        }),
        Connect.Field.new!(%{
          name: :count,
          type: :integer,
          minimum: 1,
          maximum: 10
        }),
        Connect.Field.new!(%{
          name: :tags,
          type: {:array, :string},
          min_length: 1,
          max_length: 2
        })
      ])

    assert {:ok, %{title: "Valid", count: 5, tags: ["one"]}} =
             Zoi.parse(schema, %{title: "Valid", count: 5, tags: ["one"]})

    assert {:error, _errors} = Zoi.parse(schema, %{title: "No", count: 11, tags: []})

    json_schema = Connect.Schema.to_json_schema(schema)

    assert %{
             "type" => "object",
             "additionalProperties" => false,
             "properties" => %{
               "title" => %{"minLength" => 3, "maxLength" => 20},
               "count" => %{"minimum" => 1, "maximum" => 10},
               "tags" => %{"minItems" => 1, "maxItems" => 2}
             }
           } = json_schema

    assert Connect.Schema.strict_object?(json_schema)
    assert byte_size(Connect.Schema.digest(json_schema)) == 64
  end

  test "field constraints reject incompatible types" do
    assert_raise Connect.Error.ValidationError, ~r/Field constraint/, fn ->
      Connect.zoi_schema_from_fields([
        Connect.Field.new!(%{name: :bad, type: :boolean, min_length: 1})
      ])
    end
  end

  test "catalog JSON Schema accepts nested field contracts and root requirements" do
    fields = [
      Connect.Field.new!(%{
        name: :items,
        type: {:array, :map},
        required?: true,
        json_schema: %{
          "type" => "array",
          "minItems" => 1,
          "items" => %{
            "type" => "object",
            "additionalProperties" => false,
            "required" => ["id"],
            "properties" => %{"id" => %{"type" => "integer", "minimum" => 1}}
          }
        }
      }),
      Connect.Field.new!(%{name: :name, type: :string})
    ]

    schema =
      fields
      |> Connect.zoi_schema_from_fields()
      |> Connect.Schema.to_json_schema(fields, Connect.Schema.at_least_one_of([:items, :name]))

    assert get_in(schema, ["properties", "items", "items", "properties", "id"]) == %{
             "type" => "integer",
             "minimum" => 1
           }

    assert schema["anyOf"] == [
             %{"required" => ["items"]},
             %{"required" => ["name"]}
           ]
  end
end
