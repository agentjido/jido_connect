defmodule Jido.Connect.Google.Drive.Handlers.Actions.ListItems do
  @moduledoc false

  alias Jido.Connect.Google.Drive.Client.FileStorage

  def run(input, %{credentials: credentials}) do
    FileStorage.list_items(input, credentials.access_token)
  end
end
