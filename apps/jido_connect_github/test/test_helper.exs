ExUnit.start()

unless Code.ensure_loaded?(Jido.Connect.GitHub.TestSupport.ActionRuntime) do
  Code.require_file("support/action_runtime.ex", __DIR__)
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [
  jido_connect_github: [
    github_req_options: [plug: {Req.Test, :github_api}],
    github_oauth_req_options: [plug: {Req.Test, :github_oauth}]
  ]
]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)
