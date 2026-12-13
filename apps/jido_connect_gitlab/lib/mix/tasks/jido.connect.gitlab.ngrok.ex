defmodule Mix.Tasks.Jido.Connect.Gitlab.Ngrok do
  @moduledoc """
  Starts an ngrok tunnel for the local demo host and prints GitLab URLs.

      mix jido.connect.gitlab.ngrok
      mix jido.connect.gitlab.ngrok --port 4001

  This is a convenience wrapper around `mix jido.connect.ngrok --provider gitlab`.
  """

  use Mix.Task

  @shortdoc "Starts an ngrok tunnel for GitLab integration demos"

  @impl Mix.Task
  def run(args) do
    Mix.Tasks.Jido.Connect.Ngrok.run(["--provider", "gitlab" | args])
  end
end
