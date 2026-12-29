ExUnit.start(exclude: [:live_smoke])

unless Code.ensure_loaded?(Jido.Connect.TestSupport.LiveSmoke) do
  Code.require_file("../../jido_connect/test/support/live_smoke.ex", __DIR__)
end

unless Code.ensure_loaded?(Jido.Connect.Google.TestSupport.ConnectorContracts) do
  Code.require_file(
    "../../jido_connect_google/test/support/google_connector_contracts.ex",
    __DIR__
  )
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [
  jido_connect_google: [google_req_options: [plug: {Req.Test, :google_api}]],
  jido_connect_google_drive: [google_drive_api_base_url: "https://drive.test"]
]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)

unless Code.ensure_loaded?(Jido.Connect.Google.Drive.TestSupport.ActionRuntime) do
  Code.require_file("support/action_runtime.ex", __DIR__)
end
