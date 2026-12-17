# Shared services on a Jido V3 agent

**Design proposal · 17 December 2026** · [V3 source](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143) · [11 proposed groups](../reference/connector-catalog.md#recommended-order)

Implement shared operations in the **Jido Connect umbrella** on
`release/3.0`. Use **one `Jido.Connect.Plugin` per agent**. Give the agent
a named binding for each role, such as `:files` or `:calendar`. The host
selects an account for each binding on each turn.

| Owner | What goes there |
| --- | --- |
| `apps/jido_connect` | Define the input, result, errors and common tests for one operation at a time. Keep the existing catalog, plugin, authorization and execution path. |
| `apps/jido_connect_google_drive`, `apps/jido_connect_microsoft_onedrive` | Declare each supported action. Map IDs, permissions, fields, scopes, policy requirements and provider errors. Test the real handler with recorded or synthetic responses. |
| Host application | Declare routes and bindings. Select accounts, check actor access and resolve short-lived leases. Decide which data can appear in replies and which tools an AI agent may use. |

This is an additive proposal. Keep the V2 implementation of
[FileStorage](https://github.com/agentjido/jido_connect/blob/0a318b368b1441834625c47f3a84a81710e50a81/apps/jido_connect/lib/jido_connect/contracts/file_storage.ex)
and the current V3 native actions. Jido core already supplies the agent,
routes and turn lifecycle. A plugin for each group would repeat binding and
authorization rules. A separate service package would add a dependency
before a second consumer needs it.

[Run the local examples](../examples/service-contracts/README.md) to check a
native Drive read, compare fixture providers and reproduce the schema results.

## A native Drive read today

This example targets the pinned V3 source with Jido `3.0.0-beta.3`.
The agent exposes one action. The route returns file metadata in the reply
and keeps the state unchanged.

```elixir
defmodule MyApp.FileReader do
  use Jido.Agent, name: "file_reader", plugins: [Jido.Connect.Plugin]
  alias Jido.Connect.Google.Drive

  state do
    schema(Jido.Joi.object(%{}))
  end

  connect do
    binding :files, Drive do
      actions([Drive.Actions.GetFile])
    end
  end

  routes do
    signal_source("/files")

    route "drive.file.get", Drive.Actions.GetFile, as: :get_file do
      state(:unchanged)
      reply("drive.file.found", from: output(:file))
    end
  end
end
```

The host starts the agent and supplies its server PID as `server`. Here,
`connection` is a connected `Jido.Connect.Connection` for the tenant
`"demo"`, with provider `:google_drive`, profile `:user` and the Drive
metadata read scope. `MyApp.FilesHost` stands for the host's policy and
credential resolver. Its `authorize/4` checks the target. Its
`resolve_lease/3` obtains a short-lived credential lease for this operation.

```elixir
files_context = Jido.Connect.Context.new!(%{
  tenant_id: "demo",
  actor: %{id: "reader", type: :agent},
  connection: connection,
  policy: MyApp.FilesHost,
  credential_resolver: MyApp.FilesHost
})
```

Send the ID in the signal. Pass the trusted context separately under the
binding name. In this example the fixture returns `"Notes.txt"`.

```elixir
signal = MyApp.FileReader.get_file_signal!(%{file_id: "A1"})
opts = [context: %{connect: %{files: files_context}}]

{:ok, %{status: :committed, reply: %{data: file}}} =
  Jido.AgentServer.call(server, signal, opts)

file.name
```

A successful call to the server can still report a failed turn. The example
matches a committed turn. Production callers must handle other statuses
and transport errors before reading the reply. Restrict reply fields in a
host flow if the recipient may see only a summary.

### How the action runs

1. The agent route picks a generated action. The
   [Connect plugin](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/plugin.ex)
   checks each selected action against the provider manifest. It matches
   the action and current signal to exactly one binding at execution time.
2. The host supplies a context for that binding. The connection or selector
   must match the integration ID. For this agent, `:google` fails the check.
   Use distinct exact `signals` lists if two bindings select the same action.
   Supplying one live context cannot resolve an ambiguous selection.
3. The [generated action](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/module_generator.ex)
   delegates to [the action runtime](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/action_runtime.ex).
   Connect resolves access and checks the lease and scopes. The provider
   handler performs the read. Connect validates the result before the reply.

## Proposed shared read

Expose a **new** action named `:storage_get_item` in each provider. V3
[generates the action module from this name](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/jido/projection_builder.ex).
Use `metadata(%{contract: "file_storage.v1", operation: "get_item"})`
in the provider declaration. Verify the contract with shared tests.
Metadata alone cannot enforce an input or result schema.

The following agent uses a **proposed** action. The pinned Drive and
OneDrive packages do not yet supply `Actions.StorageGetItem`.

```elixir
defmodule MyApp.StorageReader do
  use Jido.Agent, name: "storage_reader", plugins: [Jido.Connect.Plugin]
  alias Jido.Connect.Google.Drive, as: Files

  state do
    schema(Jido.Joi.object(%{}))
  end

  connect do
    binding :files, Files do
      actions([Files.Actions.StorageGetItem])
    end
  end

  routes do
    signal_source("/files")

    route "files.get", Files.Actions.StorageGetItem, as: :get_item do
      state(:unchanged)
      reply("files.found", from: output(:item))
    end
  end
end
```

```elixir
signal = MyApp.StorageReader.get_item_signal!(%{item_id: "A1"})
opts = [context: %{connect: %{files: files_context}}]

{:ok, %{status: :committed, reply: %{data: item}}} =
  Jido.AgentServer.call(server, signal, opts)

{item.id, item.name, item.kind}
```

For an agent compiled for OneDrive, change the alias to
`alias Jido.Connect.MicrosoftOnedrive, as: Files`. Supply a matching
`:microsoft_onedrive` context and an ID from that account. The signal
type, input keys and reply shape remain the same.

| Binding target | Provider action ID | Provider mapping |
| --- | --- | --- |
| Drive | `google.drive.storage.item.get` | Convert `item_id` to `file_id`. Map the MIME type and parents to the common item. |
| OneDrive | `microsoft.onedrive.storage.item.get` | Pass `item_id`. Read the file or folder facet and parent reference. |

The action returns `%{item: item}`. The route sends just the item in
`reply.data`. For a file this can be
`%{id: "A1", name: "Notes.txt", kind: "file", parent_ids: [], permissions: nil}`.
Use `nil` when the provider did not supply permission data. See the
[contract examples](../adr/service-contracts.md#first-comparison--file-storage)
for required fields and optional features.

**Selecting providers.** The alias fixes the provider when the agent
compiles. The context can select a different account for that provider.
For a host that needs both providers at run time, declare both bindings
and separate routes. Let trusted host code choose the route and matching
context. For dynamic discovery, use a reviewed catalog pack and the
[proposed host lookup](../adr/service-contracts.md#host-example). Never
derive a module name or account from untrusted signal data.

### A second group uses the same plugin

For the proposed calendar operation, a host can add a second binding
inside the existing `connect` block. Alias `Jido.Connect.Google.Calendar`
or `Jido.Connect.MicrosoftCalendar` as `Events` when compiling the agent.

```elixir
binding :calendar, Events do
  actions([Events.Actions.CalendarGetEvent])
end
```

Add the corresponding route inside `routes`. The host passes the current
calendar context under `connect.calendar` and includes both IDs in the
signal. The route returns only the [common event](../adr/service-contracts.md#second-example--calendar-events).

```elixir
route "calendar.event.get", Events.Actions.CalendarGetEvent, as: :get_event do
  state(:unchanged)
  reply("calendar.event.found", from: output(:event))
end
```

These snippets describe the second pilot. The native calendar actions
currently use `Actions.GetEvent`.

## Which plugin to use

| Need | V3 API |
| --- | --- |
| Route a known action or select a trigger | Install `Jido.Connect.Plugin`. Declare each route on the agent. The host handles polling and webhook delivery. |
| Inspect a connector and show availability | Call `Jido.Connect.Google.Drive.Plugin.tool_availability/1`. Generated provider plugins expose metadata only. |
| Offer catalog search, description and calls | [`Jido.Connect.Catalog.Plugin`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/catalog/plugin.ex) supplies configuration and route suggestions. The host installs the routes. |
| Give a model specific read tools | Build a [`Jido.Connect.AI.CatalogToolSource`](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect/lib/jido_connect/ai/catalog_tool_source.ex) from an explicit reviewed pack. |

A binding alone does not expose every connector action to an AI model.
This current V3 example loads one tool named `google_drive_file_get`.

```elixir
pack = Jido.Connect.Catalog.Pack.new!(%{
  id: :file_reader,
  allowed_tools: [{:google_drive, :action, "google.drive.file.get"}]
})

{:ok, source} = Jido.Connect.AI.CatalogToolSource.new(Jido.Connect.Google.Drive, pack)
{:ok, [tool]} = Jido.AI.ToolSource.load(%{jido_ai_tool_sources: [source]})
tool.name
```

Tool discovery requires no credentials. At execution, supply the current
integration context and lease through the host. The signal name belongs
to the host. The tool name comes from the provider's generated action.
Changing the provider can change the tool name. Keep an explicit tool
reference for each approved action. The tool source checks the
reviewed fingerprint and rejects mutation tools. Keep writes on the
separate preparation and approval path.

## Evidence and next checks

Local checks used the pinned V3 packages and synthetic data. The
[diagnostic](../examples/service-contracts/service_read_baseline.exs) compares
the published schemas with runtime validation. The
[routing example](../examples/service-contracts/paired_services.exs) checks
the proposed file and calendar signals.

- A running Drive agent returned `Notes.txt` for `A1`. A missing context,
  a family ID, a different provider and a denied target produced failed
  turns with no further HTTP requests. The tool source loaded one read.
- A routed OneDrive read reached the fixture, then **failed output
  validation at `:item`**. The
  [handler](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/handlers/actions/get_item.ex)
  returns a `DriveItem` struct. The
  [action](https://github.com/agentjido/jido_connect/blob/d69c98f0383655d4b6172efc9c231238d2f9e143/apps/jido_connect_microsoft_onedrive/lib/jido_connect/microsoft_onedrive/actions/read.ex)
  declares a map. Zoi accepted the same item after `Map.from_struct/1`.
  Check nested facets and sensitive fields before adopting a public map.
  Add a test through the generated action and agent route. A handler test
  alone misses this failure.
- The same test failed for SharePoint library reads at `:item` because
  SharePoint selects the OneDrive handler. Microsoft Calendar failed at
  `:event` with a typed event struct. Google Calendar committed the
  date-only fixture. See the [five native checks](../plans/2026-12-17-service-contracts.md#current-system-and-measured-baseline).
- Two agents each used one plugin with a file binding and a calendar
  binding. Four fixture providers returned the expected replies through
  `files.get` and `calendar.event.get`. This tested binding and routing only. The real shared adapters, nested validation,
  optional permission behavior and live accounts remain untested.

Start with the [implementation sequence](../plans/2026-12-17-service-contracts.md#v3-implementation-sequence).
