defmodule Jido.Connect.OperationChecks do
  @moduledoc false

  alias Jido.Connect.WebhookVerification

  @spec missing_metadata?(map(), atom()) :: boolean()
  def missing_metadata?(operation, field), do: Map.get(operation, field) in [nil, ""]

  @spec unknown_references(term(), MapSet.t()) :: list()
  def unknown_references(references, known_ids) do
    references
    |> List.wrap()
    |> Enum.reject(&MapSet.member?(known_ids, &1))
  end

  @spec mutating_risk?(term()) :: boolean()
  def mutating_risk?(risk), do: risk not in [:read, :metadata]

  @spec missing_mutation?(%{required(:risk) => term(), required(:mutation?) => boolean()}) ::
          boolean()
  def missing_mutation?(action), do: mutating_risk?(action.risk) and not action.mutation?

  @spec missing_confirmation?(term()) :: boolean()
  def missing_confirmation?(confirmation), do: confirmation in [nil, :none]

  @spec unconfirmed_mutating_risk?(term(), term()) :: boolean()
  def unconfirmed_mutating_risk?(risk, confirmation),
    do: mutating_risk?(risk) and missing_confirmation?(confirmation)

  @spec missing_poll_contract?(map()) :: boolean()
  def missing_poll_contract?(%{kind: :poll} = trigger),
    do: is_nil(trigger.checkpoint) or is_nil(trigger.dedupe)

  def missing_poll_contract?(_trigger), do: false

  @spec missing_webhook_verification?(map()) :: boolean()
  def missing_webhook_verification?(%{kind: :webhook} = trigger),
    do: not WebhookVerification.declared?(trigger.verification)

  def missing_webhook_verification?(_trigger), do: false
end
