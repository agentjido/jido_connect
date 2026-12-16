defmodule Jido.Connect.Google.Drive.Handlers.Actions.GetItem do
  @moduledoc false

  alias Jido.Connect.Google.Drive.Client.FileStorage

  def run(input, %{credentials: credentials}) do
    FileStorage.get_item(input, credentials.access_token)
  end
end
