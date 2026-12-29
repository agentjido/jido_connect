ExUnit.start(exclude: [:live_smoke])

unless Code.ensure_loaded?(Jido.Connect.TestSupport.LiveSmoke) do
  Code.require_file("../../jido_connect/test/support/live_smoke.ex", __DIR__)
end

unless Code.ensure_loaded?(Jido.Connect.Slack.TestSupport.LiveSlack) do
  Code.require_file("support/live_slack.ex", __DIR__)
end

unless Code.ensure_loaded?(Jido.Connect.Slack.TestSupport.CapturedDelivery) do
  Code.require_file("support/captured_delivery.ex", __DIR__)
end

unless Code.ensure_loaded?(Jido.Connect.Slack.TestSupport.SyntheticFixture) do
  Code.require_file("support/synthetic_fixture.ex", __DIR__)
end

unless Code.ensure_loaded?(Jido.Connect.Slack.TestSupport.ActionRuntime) do
  Code.require_file("support/action_runtime.ex", __DIR__)
end

# Client tests stub each API under one Req.Test name. Req.Test keeps a stub
# with the test process that defines it, so async tests never see another
# test's stub.
stub_env = [
  jido_connect_slack: [
    slack_req_options: [plug: {Req.Test, :slack_api}],
    slack_upload_req_options: [plug: {Req.Test, :slack_api}],
    slack_oauth_req_options: [plug: {Req.Test, :slack_oauth}]
  ]
]

Application.put_all_env(stub_env)

ExUnit.after_suite(fn _ ->
  for {app, env} <- stub_env, {key, _value} <- env, do: Application.delete_env(app, key)
end)
