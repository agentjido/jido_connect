ExUnit.start(exclude: [:live_smoke])

# Ensure Req.Test.Ownership is running so that client tests using
# `setup {Req.Test, :verify_on_exit!}` work even when the umbrella
# cannot start the full application supervision tree.
unless Process.whereis(Req.Test.Ownership) do
  {:ok, _} = Req.Test.Ownership.start_link(name: Req.Test.Ownership)
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [jido_connect_notion: [notion_req_options: [plug: {Req.Test, :notion_api}]]]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)
