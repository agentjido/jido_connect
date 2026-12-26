defmodule Jido.Connect.PostHog.Client.RequestTest do
  use ExUnit.Case, async: false

  alias Jido.Connect.PostHog.Client
  alias Jido.Connect.PostHog.Handlers.Actions
  alias Plug.Conn

  setup do
    previous = Application.fetch_env(:jido_connect_posthog, :posthog_req_options)

    Application.put_env(:jido_connect_posthog, :posthog_req_options,
      plug: {Req.Test, __MODULE__},
      retry: false
    )

    on_exit(fn ->
      case previous do
        {:ok, options} ->
          Application.put_env(:jido_connect_posthog, :posthog_req_options, options)

        :error ->
          Application.delete_env(:jido_connect_posthog, :posthog_req_options)
      end
    end)
  end

  @requests [
    {:list_events, ["token"]},
    {:get_event, ["one", "token"]},
    {:list_persons, ["token"]},
    {:get_person, ["one", "token"]},
    {:list_insights, ["token"]},
    {:get_insight, ["one", "token"]},
    {:run_query, ["token", "demo"]},
    {:capture_event, ["token", "one", "one"]},
    {:batch_capture_events, ["token", [%{event: "demo"}]]},
    {:decide_feature_flag, ["one", "one", "token"]},
    {:list_feature_flags, ["token"]},
    {:get_feature_flag, ["one", "token"]}
  ]

  for {operation, arguments} <- @requests do
    test "#{operation} authenticates and returns the denied request" do
      Req.Test.stub(__MODULE__, fn conn ->
        assert Conn.get_req_header(conn, "authorization") == ["Bearer token"]
        send(self(), {:request, conn.method, conn.request_path})
        conn |> Conn.put_status(403) |> Req.Test.json(%{"error" => "denied"})
      end)

      assert {:ok, %Req.Response{status: 403}} =
               Client.unquote(operation)(unquote_splicing(Macro.escape(arguments)))

      assert_received {:request, _method, "/" <> _path}
    end
  end

  @input %{
    event_id: "event",
    event: "view",
    distinct_id: "user",
    events: [%{event: "view"}],
    flag_id: "flag",
    flag_key: "new",
    insight_id: "one",
    query: "SELECT 1",
    date_from: "2026-01-01",
    limit: 1
  }
  @context %{credentials: %{api_key: "token"}}
  @actions [
    {Actions.ListEvents, "events_list"},
    {Actions.GetEvent, "event_common"},
    {Actions.ListPersons, "persons_list"},
    {Actions.GetPerson, "person_common"},
    {Actions.ListInsights, "insights_list"},
    {Actions.GetInsight, "insight_common"},
    {Actions.ListFeatureFlags, "feature_flags_list"},
    {Actions.GetFeatureFlag, "feature_flag_common"},
    {Actions.EvaluateFeatureFlag, "flag_evaluation_common"},
    {Actions.RunQuery, "query_result_common"},
    {Actions.CaptureEvent, nil},
    {Actions.BatchCaptureEvents, nil}
  ]

  for {action, fixture} <- @actions do
    test "#{action} handles a successful response" do
      data = fixture(unquote(fixture))
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, data) end)
      assert {:ok, result} = unquote(action).run(@input, @context)
      assert is_map(result)
    end

    test "#{action} distinguishes denied requests from network failures" do
      Req.Test.stub(__MODULE__, fn conn ->
        conn |> Conn.put_status(403) |> Req.Test.json(%{"message" => "denied"})
      end)

      assert {:error, %{provider: :posthog}} = unquote(action).run(@input, @context)
      Req.Test.stub(__MODULE__, fn conn -> Req.Test.transport_error(conn, :timeout) end)
      assert {:error, %{provider: :posthog}} = unquote(action).run(@input, @context)
    end
  end

  defp fixture(nil), do: %{"status" => 1}

  defp fixture(name) do
    Path.join(__DIR__, "fixtures/posthog/#{name}.json") |> File.read!() |> Jason.decode!()
  end

  test "resolves injected and default clients separately" do
    assert Client.resolve(%{posthog_client: __MODULE__}) == __MODULE__
    assert Client.resolve(%{}) == Client
    assert Client.credential_token(%{}) == nil
  end

  test "handles empty provider responses without inventing records" do
    Req.Test.stub(__MODULE__, fn conn -> Req.Test.json(conn, %{}) end)

    for action <- [
          Actions.GetEvent,
          Actions.GetPerson,
          Actions.GetInsight,
          Actions.GetFeatureFlag,
          Actions.ListPersons,
          Actions.ListEvents
        ] do
      assert {:ok, %{}} = action.run(@input, @context)
    end

    assert {:ok, %{flags: []}} = Actions.ListFeatureFlags.run(@input, @context)
    assert {:ok, %{insights: []}} = Actions.ListInsights.run(@input, @context)
  end
end
