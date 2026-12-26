defmodule Jido.Connect.Jira.Handlers.Actions.GetIssue do
  @moduledoc false

  alias Jido.Connect.Jira.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, runtime) do
    client = Client.resolve(runtime)

    with {:ok, request} <- Client.request_context(runtime) do
      client.get_issue(input.issue_key, request, fields: Map.get(input, :fields))
    end
  end
end
