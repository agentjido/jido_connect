defmodule Jido.Connect.Google.Tasks.Handlers.Actions.CreateTask do
  @moduledoc false

  alias Jido.Connect.Google.Tasks.Handlers.Actions.Helpers

  @reason :invalid_task_request

  @spec run(map(), map()) :: {:ok, map()} | {:error, term()}
  def run(input, %{credentials: credentials}) do
    input = Helpers.normalize_strings(input, [:task_list_id, :title])

    with :ok <- Helpers.require_present(input, :task_list_id, @reason),
         :ok <- Helpers.require_present(input, :title, @reason),
         {:ok, client} <- Helpers.fetch_client(credentials),
         {:ok, task} <-
           client.create_task(input, Map.get(credentials, :access_token)) do
      {:ok, %{task: Helpers.public_map(task)}}
    end
  end
end
