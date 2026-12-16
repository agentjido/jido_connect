defmodule Jido.Connect.Google.Drive.Handlers.Actions.MoveItem do
  @moduledoc false

  alias Jido.Connect.Google.Drive.Client.FileStorage

  def run(input, %{credentials: credentials}) do
    FileStorage.move_item(input, credentials.access_token)
  end
end
