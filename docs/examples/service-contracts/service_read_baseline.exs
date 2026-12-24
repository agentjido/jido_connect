# Compare Zoi with the catalog schema and replay five native reads.
# The comparison changes a copy of the JSON Schema in memory.
# Inspect the turn statuses. The baseline contains three failed reads.
# Use a new Mix process on Jido Connect V3 at d69c98f0.
# See README.md in this directory for commands and expected results.

alias Jido.Connect.Catalog
%{diagnostics: [], items: items} = Catalog.items_with_diagnostics()
actions = Enum.filter(items, &(&1.type == :action))

inputs =
  for i <- actions do
    op = Enum.find(i.integration_module.integration().actions, &(&1.id == i.id))
    schema = i.input_json_schema
    required = Map.get(schema, "required", [])

    changes =
      for f <- i.input,
          !f.required? and not is_nil(f.default) and to_string(f.name) in required,
          do: to_string(f.name)

    runtime = match?({:ok, _}, Zoi.parse(op.input_schema, %{}))

    orig =
      case JSV.build(schema) do
        {:ok, js} -> if match?({:ok, _}, JSV.validate(%{}, js)), do: :accept, else: :reject
        _ -> :invalid
      end

    projected =
      if changes == [] do
        orig
      else
        altered = Map.put(schema, "required", required -- changes)
        {:ok, js} = JSV.build(altered)
        if match?({:ok, _}, JSV.validate(%{}, js)), do: :accept, else: :reject
      end

    %{
      id: i.id,
      provider: i.provider,
      runtime: runtime,
      orig: orig,
      projected: projected,
      changes: changes,
      overlay: op.input_json_schema_overlay
    }
  end

IO.puts("Catalog entries: #{length(items)}. Actions: #{length(actions)}")

IO.inspect(Enum.frequencies_by(inputs, &{&1.runtime, &1.orig, &1.projected}),
  label: "Zoi accepts {}, published schema, candidate schema"
)

fields = Enum.filter(inputs, &(&1.changes != []))

IO.inspect(
  {length(fields), length(Enum.uniq_by(fields, & &1.provider)),
   Enum.sum(Enum.map(fields, &length(&1.changes)))},
  label: "Actions, providers, required fields with optional defaults"
)

IO.inspect(Enum.count(fields, &(&1.overlay not in [%{}, nil])),
  label: "Affected actions with root overlays"
)

IO.inspect(Enum.count(inputs, &(&1.orig == :invalid or &1.runtime != (&1.projected == :accept))),
  label: "Remaining empty-object disagreements or invalid schemas"
)

defmodule Probe.Agent do
  use Jido.Agent, name: "probe_reads", plugins: [Jido.Connect.Plugin]

  state do
    schema(Jido.Joi.object(%{}))
  end

  connect do
    binding :google_drive, Jido.Connect.Google.Drive do
      actions([Jido.Connect.Google.Drive.Actions.GetFile])
    end

    binding :microsoft_onedrive, Jido.Connect.MicrosoftOnedrive do
      actions([Jido.Connect.MicrosoftOnedrive.Actions.GetItem])
    end

    binding :microsoft_sharepoint, Jido.Connect.MicrosoftSharepoint do
      actions([Jido.Connect.MicrosoftSharepoint.Actions.GetLibraryItem])
    end

    binding :google_calendar, Jido.Connect.Google.Calendar do
      actions([Jido.Connect.Google.Calendar.Actions.GetEvent])
    end

    binding :microsoft_calendar, Jido.Connect.MicrosoftCalendar do
      actions([Jido.Connect.MicrosoftCalendar.Actions.GetEvent])
    end
  end

  routes do
    signal_source("/probe")

    route "probe.google_drive.get", Jido.Connect.Google.Drive.Actions.GetFile,
      as: :google_drive do
      state(:unchanged)
      reply("probe.found", from: output(:file))
    end

    route "probe.microsoft_onedrive.get", Jido.Connect.MicrosoftOnedrive.Actions.GetItem,
      as: :microsoft_onedrive do
      state(:unchanged)
      reply("probe.found", from: output(:item))
    end

    route "probe.microsoft_sharepoint.get",
          Jido.Connect.MicrosoftSharepoint.Actions.GetLibraryItem, as: :microsoft_sharepoint do
      state(:unchanged)
      reply("probe.found", from: output(:item))
    end

    route "probe.google_calendar.get", Jido.Connect.Google.Calendar.Actions.GetEvent,
      as: :google_calendar do
      state(:unchanged)
      reply("probe.found", from: output(:event))
    end

    route "probe.microsoft_calendar.get", Jido.Connect.MicrosoftCalendar.Actions.GetEvent,
      as: :microsoft_calendar do
      state(:unchanged)
      reply("probe.found", from: output(:event))
    end
  end
end

defmodule Probe.Host do
  @behaviour Jido.Connect.CredentialResolver
  alias Jido.Connect.{Connection, Context, CredentialLease}

  def binding_context(provider, scope) do
    c =
      Connection.new!(%{
        id: "test",
        provider: provider,
        profile: :user,
        tenant_id: "demo",
        owner_type: :tenant,
        owner_id: "demo",
        credential_ref: "fixture",
        status: :connected,
        scopes: [scope]
      })

    Context.new!(%{
      tenant_id: "demo",
      actor: %{id: "reader", type: :agent},
      connection: c,
      policy: __MODULE__,
      credential_resolver: __MODULE__
    })
  end

  def authorize(%{risk: :read}, _, _, _), do: :ok
  def authorize(_, _, _, _), do: {:error, :denied}
  @impl true
  def resolve_lease(%Context{connection: %{credential_ref: "fixture"} = c}, _, _) do
    CredentialLease.from_connection(c, %{access_token: "stub"},
      expires_at: DateTime.add(DateTime.utc_now(), 60)
    )
  end

  def fixture(conn) do
    "GET" = conn.method
    p = conn.request_path
    IO.puts("GET #{p}")

    reply =
      cond do
        String.contains?(p, "events/") && String.contains?(p, "/me/") ->
          %{
            "id" => "e",
            "subject" => "Holiday",
            "isAllDay" => true,
            "isCancelled" => false,
            "start" => %{"dateTime" => "2027-01-01T00:00:00", "timeZone" => "UTC"},
            "end" => %{"dateTime" => "2027-01-02T00:00:00", "timeZone" => "UTC"}
          }

        String.contains?(p, "events/") ->
          %{
            "id" => "e",
            "summary" => "Holiday",
            "status" => "confirmed",
            "start" => %{"date" => "2027-01-01"},
            "end" => %{"date" => "2027-01-02"}
          }

        String.contains?(p, "items/") ->
          %{"id" => "a", "name" => "Notes.txt", "file" => %{"mimeType" => "text/plain"}}

        true ->
          %{"id" => "a", "name" => "Notes.txt", "mimeType" => "text/plain"}
      end

    Req.Test.json(conn, reply)
  end
end

Application.put_env(:jido_connect_google_drive, :google_drive_api_base_url, "https://drive.test")

Application.put_env(
  :jido_connect_google_calendar,
  :google_calendar_api_base_url,
  "https://calendar.test"
)

Application.put_env(:jido_connect_google, :google_req_options, plug: &Probe.Host.fixture/1)
Application.put_env(:jido_connect_microsoft, :microsoft_graph_base_url, "https://graph.test")
Application.put_env(:jido_connect_microsoft, :microsoft_req_options, plug: &Probe.Host.fixture/1)
{:ok, runtime} = Jido.start_link(name: Probe.Run, namespace: "files/test")
{:ok, server} = Jido.start_agent(Probe.Run, Probe.Agent, id: "baseline")
:ok = Jido.AgentServer.await_ready(server)

for {provider, signal, scope} <- [
      {:google_drive, Probe.Agent.google_drive_signal!(%{file_id: "a"}),
       "https://www.googleapis.com/auth/drive.metadata.readonly"},
      {:microsoft_onedrive, Probe.Agent.microsoft_onedrive_signal!(%{item_id: "a"}),
       "Files.Read"},
      {:microsoft_sharepoint,
       Probe.Agent.microsoft_sharepoint_signal!(%{drive_id: "d", item_id: "a"}),
       "Files.Read.All"},
      {:google_calendar, Probe.Agent.google_calendar_signal!(%{calendar_id: "c", event_id: "e"}),
       "https://www.googleapis.com/auth/calendar.events.readonly"},
      {:microsoft_calendar,
       Probe.Agent.microsoft_calendar_signal!(%{calendar_id: "c", event_id: "e"}),
       "Calendars.Read"}
    ] do
  ctx = Probe.Host.binding_context(provider, scope)
  {:ok, r} = Jido.AgentServer.call(server, signal, context: %{connect: %{provider => ctx}})

  IO.inspect(
    {provider, r.status,
     r.reply && Map.take(r.reply.data, [:file_id, :event_id, :name, :subject, :summary]),
     r.error && Map.take(r.error, [:message, :reason, :details])},
    limit: 28
  )
end

Supervisor.stop(runtime)

for {module, field, input} <- [
      {Jido.Connect.MicrosoftOnedrive.Actions.GetItem, :item, %{item_id: "a"}},
      {Jido.Connect.MicrosoftSharepoint.Actions.GetLibraryItem, :item,
       %{drive_id: "d", item_id: "a"}},
      {Jido.Connect.MicrosoftCalendar.Actions.GetEvent, :event,
       %{calendar_id: "c", event_id: "e"}}
    ] do
  projection = module.jido_connect_projection()

  action =
    Enum.find(
      projection.integration_module.integration().actions,
      &(&1.id == projection.action_id)
    )

  {:ok, output} = action.handler.run(input, %{credentials: %{access_token: "fixture"}})
  validate = fn data -> match?({:ok, _}, Zoi.parse(projection.output_schema, data)) end

  converted =
    Map.update!(output, field, fn v -> if is_struct(v), do: Map.from_struct(v), else: v end)

  IO.inspect({module, validate.(output), validate.(converted)},
    label: "Action, native output accepted, top-level map accepted"
  )
end
