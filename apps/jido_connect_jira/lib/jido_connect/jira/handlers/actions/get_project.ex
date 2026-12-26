defmodule Jido.Connect.Jira.Handlers.Actions.GetProject do
  @moduledoc false

  alias Jido.Connect.Jira.Client

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, runtime) do
    client = Client.resolve(runtime)

    with {:ok, request} <- Client.request_context(runtime) do
      client.get_project(input.project_key, request)
    end
  end
end
