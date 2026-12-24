defmodule Jido.Connect.Dsl.AuthProfile do
  @moduledoc false

  @type t :: %__MODULE__{
          id: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          kind: Jido.Connect.auth_kind() | nil,
          owner: atom() | nil,
          subject: atom() | nil,
          label: String.t() | nil,
          authorize_url: String.t() | nil,
          token_url: String.t() | nil,
          callback_path: String.t() | nil,
          token_field: atom() | nil,
          refresh_token_field: atom() | nil,
          setup: atom() | nil,
          scopes: [String.t()],
          default_scopes: [String.t()],
          optional_scopes: [String.t()],
          credential_fields: [atom()],
          lease_fields: [atom()],
          fields: [atom()] | nil,
          pkce?: boolean(),
          refresh?: boolean(),
          revoke?: boolean(),
          default?: boolean(),
          metadata: map()
        }

  defstruct [
    :id,
    :__identifier__,
    :__spark_metadata__,
    :kind,
    :owner,
    :subject,
    :label,
    :authorize_url,
    :token_url,
    :callback_path,
    :token_field,
    :refresh_token_field,
    :setup,
    scopes: [],
    default_scopes: [],
    optional_scopes: [],
    credential_fields: [],
    lease_fields: [],
    fields: [],
    pkce?: false,
    refresh?: false,
    revoke?: false,
    default?: false,
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.Capability do
  @moduledoc false

  @type t :: %__MODULE__{
          name: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          id: String.t() | nil,
          kind: atom() | nil,
          feature: atom() | nil,
          label: String.t() | nil,
          description: String.t() | nil,
          status: atom() | nil,
          metadata: map()
        }

  defstruct [
    :name,
    :__identifier__,
    :__spark_metadata__,
    :id,
    :kind,
    :feature,
    :label,
    :description,
    status: :available,
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.PolicyRequirement do
  @moduledoc false

  @type t :: %__MODULE__{
          name: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          id: atom() | nil,
          label: String.t() | nil,
          description: String.t() | nil,
          subject: term(),
          owner: term(),
          decision: atom(),
          metadata: map()
        }

  defstruct [
    :name,
    :__identifier__,
    :__spark_metadata__,
    :id,
    :label,
    :description,
    :subject,
    :owner,
    decision: :allow_operation,
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.Requirements do
  @moduledoc false

  @type t :: %__MODULE__{
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          dynamic_scopes: module() | nil,
          scopes: [String.t()]
        }

  defstruct [
    :__spark_metadata__,
    :dynamic_scopes,
    scopes: []
  ]
end

defmodule Jido.Connect.Dsl.ScopeRequirements do
  @moduledoc false

  @type t :: %__MODULE__{
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          resolver: module() | nil,
          scopes: [String.t()]
        }

  defstruct [
    :__spark_metadata__,
    :resolver,
    scopes: []
  ]
end

defmodule Jido.Connect.Dsl.AuthProfiles do
  @moduledoc false

  @type t :: %__MODULE__{
          profiles: atom() | [atom()] | nil,
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          default: atom() | nil
        }

  defstruct [
    :profiles,
    :__spark_metadata__,
    default: nil
  ]
end

defmodule Jido.Connect.Dsl.Access do
  @moduledoc false

  @type t :: %__MODULE__{
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          auth: Jido.Connect.Dsl.AuthProfiles.t() | nil,
          scopes: Jido.Connect.Dsl.ScopeRequirements.t() | nil,
          host_policy_required?: boolean(),
          policies: [atom()]
        }

  defstruct [
    :__spark_metadata__,
    :auth,
    :scopes,
    host_policy_required?: false,
    policies: []
  ]
end

defmodule Jido.Connect.Dsl.Effect do
  @moduledoc false

  @type t :: %__MODULE__{
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          risk: atom() | nil,
          confirmation: atom() | nil,
          mutation?: boolean() | nil,
          provider_idempotency?: boolean()
        }

  defstruct [
    :__spark_metadata__,
    :risk,
    :confirmation,
    mutation?: nil,
    provider_idempotency?: false
  ]
end

defmodule Jido.Connect.Dsl.NamedSchema do
  @moduledoc false

  @type t :: %__MODULE__{
          name: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          label: String.t() | nil,
          description: String.t() | nil,
          fields: [Jido.Connect.Field.t()],
          metadata: map()
        }

  defstruct [
    :name,
    :__identifier__,
    :__spark_metadata__,
    :label,
    :description,
    fields: [],
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.Action do
  @moduledoc false

  @type t :: %__MODULE__{
          name: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          id: String.t() | nil,
          label: String.t() | nil,
          description: String.t() | nil,
          resource: atom() | nil,
          verb: atom() | nil,
          data_classification: atom() | nil,
          handler: module() | nil,
          preview: module() | nil,
          auth_profiles: Jido.Connect.Dsl.AuthProfiles.t() | nil,
          access: Jido.Connect.Dsl.Access.t() | nil,
          effect: Jido.Connect.Dsl.Effect.t() | nil,
          requirements: Jido.Connect.Dsl.Requirements.t() | nil,
          input_schema: atom() | nil,
          input_json_schema_overlay: term(),
          output_schema: atom() | nil,
          tags: [atom()],
          input: Jido.Connect.Dsl.FieldGroup.t() | [Jido.Connect.Field.t()] | nil,
          output: Jido.Connect.Dsl.FieldGroup.t() | [Jido.Connect.Field.t()] | nil,
          policies: [atom()],
          mutation?: boolean(),
          provider_idempotency?: boolean(),
          risk: atom(),
          confirmation: atom(),
          metadata: map()
        }

  defstruct [
    :name,
    :__identifier__,
    :__spark_metadata__,
    :id,
    :label,
    :description,
    :resource,
    :verb,
    :data_classification,
    :handler,
    :preview,
    :auth_profiles,
    :access,
    :effect,
    :requirements,
    :input_schema,
    :input_json_schema_overlay,
    :output_schema,
    tags: [],
    input: [],
    output: [],
    policies: [],
    mutation?: false,
    provider_idempotency?: false,
    risk: :read,
    confirmation: :none,
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.Trigger do
  @moduledoc false

  @type t :: %__MODULE__{
          name: atom() | nil,
          __identifier__: term(),
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          id: String.t() | nil,
          kind: Jido.Connect.trigger_kind() | nil,
          label: String.t() | nil,
          description: String.t() | nil,
          resource: atom() | nil,
          verb: atom() | nil,
          data_classification: atom() | nil,
          handler: module() | nil,
          auth_profiles: Jido.Connect.Dsl.AuthProfiles.t() | nil,
          access: Jido.Connect.Dsl.Access.t() | nil,
          requirements: Jido.Connect.Dsl.Requirements.t() | nil,
          config_schema: atom() | nil,
          signal_schema: atom() | nil,
          tags: [atom()],
          config: Jido.Connect.Dsl.FieldGroup.t() | [Jido.Connect.Field.t()] | nil,
          signal: Jido.Connect.Dsl.FieldGroup.t() | [Jido.Connect.Field.t()] | nil,
          policies: [atom()],
          verification: map(),
          dedupe: map() | nil,
          checkpoint: atom() | nil,
          interval_ms: pos_integer() | nil,
          metadata: map()
        }

  defstruct [
    :name,
    :__identifier__,
    :__spark_metadata__,
    :id,
    :kind,
    :label,
    :description,
    :resource,
    :verb,
    :data_classification,
    :handler,
    :auth_profiles,
    :access,
    :requirements,
    :config_schema,
    :signal_schema,
    tags: [],
    config: [],
    signal: [],
    policies: [],
    verification: %{kind: :none},
    dedupe: nil,
    checkpoint: nil,
    interval_ms: nil,
    metadata: %{}
  ]
end

defmodule Jido.Connect.Dsl.Field do
  @moduledoc false

  @spec transform(Jido.Connect.Field.t()) :: {:ok, Jido.Connect.Field.t()}
  def transform(%Jido.Connect.Field{} = field), do: {:ok, field}
end

defmodule Jido.Connect.Dsl.FieldGroup do
  @moduledoc false

  @type t :: %__MODULE__{
          __spark_metadata__: Spark.Dsl.Entity.spark_meta() | nil,
          fields: [Jido.Connect.Field.t()]
        }

  defstruct [:__spark_metadata__, fields: []]
end
