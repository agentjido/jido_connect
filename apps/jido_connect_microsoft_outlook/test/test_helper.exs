ExUnit.start(exclude: [:live_smoke])

unless Code.ensure_loaded?(Jido.Connect.Microsoft.TestSupport.ConnectorContracts) do
  Code.require_file(
    "../../jido_connect_microsoft/test/support/microsoft_connector_contracts.ex",
    __DIR__
  )
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [
  jido_connect_microsoft: [
    microsoft_graph_base_url: "https://graph.test",
    microsoft_req_options: [plug: {Req.Test, :microsoft_graph}, retry: false]
  ]
]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)
