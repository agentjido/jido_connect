defmodule Jido.Connect.Taxonomy do
  @moduledoc """
  Shared catalog vocabulary for provider DSLs and generated metadata.

  This module intentionally keeps the first vocabulary small. Connector packages
  should prefer these values so host UIs can group, search, and filter hundreds
  of integrations consistently.
  """

  @categories [
    :accounting,
    :calendar,
    :collaboration,
    :crm,
    :customer_support,
    :data,
    :developer_tools,
    :ecommerce,
    :email,
    :file_storage,
    :hr,
    :marketing,
    :messaging,
    :payments,
    :productivity,
    :project_management,
    :sales,
    :security,
    :social,
    :task_management,
    :tool_bridge,
    :test
  ]

  @statuses [:available, :planned, :experimental, :deprecated]
  @visibilities [:public, :private, :internal]

  @verbs [
    :append,
    :archive,
    :call,
    :cancel,
    :clear,
    :create,
    :delete,
    :dispatch,
    :download,
    :get,
    :list,
    :merge,
    :poll,
    :read,
    :search,
    :send,
    :share,
    :sync,
    :unarchive,
    :update,
    :upload,
    :watch
  ]

  @data_classifications [
    :external_tool_input,
    :financial_data,
    :identity,
    :message_content,
    :personal_data,
    :tool_metadata,
    :workspace_content,
    :workspace_metadata
  ]

  @risks [:metadata, :read, :write, :external_write, :destructive]
  @pack_risks @risks ++ [:privileged, :mixed]
  @confirmations [:none, :required_for_ai, :always]

  @doc "Returns the known integration categories."
  @spec categories() :: [atom()]
  def categories, do: @categories

  @doc "Returns the known catalog statuses."
  @spec statuses() :: [atom()]
  def statuses, do: @statuses

  @doc "Returns the known catalog visibilities."
  @spec visibilities() :: [atom()]
  def visibilities, do: @visibilities

  @doc "Returns the known operation verbs."
  @spec verbs() :: [atom()]
  def verbs, do: @verbs

  @doc "Returns the known operation data classifications."
  @spec data_classifications() :: [atom()]
  def data_classifications, do: @data_classifications

  @doc "Returns the known action risk levels."
  @spec risks() :: [atom()]
  def risks, do: @risks

  @doc "Returns the known pack risk levels: the action risks plus `:privileged` and `:mixed`."
  @spec pack_risks() :: [atom()]
  def pack_risks, do: @pack_risks

  @doc "Returns the known confirmation modes."
  @spec confirmations() :: [atom()]
  def confirmations, do: @confirmations

  @doc "Returns whether a category is known. `nil` is allowed."
  @spec known_category?(term()) :: boolean()
  def known_category?(nil), do: true
  def known_category?(category), do: category in @categories

  @doc "Returns whether a catalog status is known."
  @spec known_status?(term()) :: boolean()
  def known_status?(status), do: status in @statuses

  @doc "Returns whether a catalog visibility is known."
  @spec known_visibility?(term()) :: boolean()
  def known_visibility?(visibility), do: visibility in @visibilities

  @doc "Returns whether an operation verb is known. `nil` is not."
  @spec known_verb?(term()) :: boolean()
  def known_verb?(nil), do: false
  def known_verb?(verb), do: verb in @verbs

  @doc "Returns whether a data classification is known. `nil` is not."
  @spec known_data_classification?(term()) :: boolean()
  def known_data_classification?(nil), do: false
  def known_data_classification?(classification), do: classification in @data_classifications

  @doc "Returns whether an action risk level is known."
  @spec known_risk?(term()) :: boolean()
  def known_risk?(risk), do: risk in @risks

  @doc "Returns whether a pack risk level is known."
  @spec known_pack_risk?(term()) :: boolean()
  def known_pack_risk?(risk), do: risk in @pack_risks

  @doc "Returns whether a confirmation mode is known."
  @spec known_confirmation?(term()) :: boolean()
  def known_confirmation?(confirmation), do: confirmation in @confirmations
end
