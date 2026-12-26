defmodule Mix.Tasks.Jido.Connect.Gitlab.Ngrok do
  @moduledoc """
  Starts an ngrok tunnel and prints example GitLab URLs for your host.
  The dev/demo app does not serve these routes.

      mix jido.connect.gitlab.ngrok
      mix jido.connect.gitlab.ngrok --port 4001

  This is a convenience wrapper around `mix jido.connect.ngrok --provider gitlab`.
  """

  use Mix.Task

  alias Mix.Tasks.Jido.Connect.Ngrok, as: Tunnel

  @shortdoc "Starts an ngrok tunnel for GitLab integration demos"

  @impl Mix.Task
  def run(args) do
    Tunnel.run(["--provider", "gitlab" | args])
  end
end
