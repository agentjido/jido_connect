# Test two agents, each with a file binding and a calendar binding.
# These fixture providers test routing. They use simulated replies.
# Use a new Mix process on Jido Connect V3 at d69c98f0.
# See README.md in this directory for commands and expected results.

defmodule Demo.EventAdapter do
  def run(%{event_id: id, calendar_id: cal}, _ctx) do
    {:ok,
     %{
       event: %{
         id: id,
         calendar_id: cal,
         title: "Office closed",
         kind: "single",
         series_id: nil,
         cancelled: false,
         all_day: true,
         start_date: "2027-01-01",
         end_date: "2027-01-02"
       }
     }}
  end
end

defmodule Demo.Calendar do
  use Jido.Connect

  integration do
    id(:demo_calendar)
    name("Demo calendar")
    category(:calendar)
  end

  catalog do
    package(:jido_connect)
    metadata(%{version: "1.0.0"})
  end

  auth do
    api_key :user do
      default?(true)
      owner(:app_user)
      subject(:user)
      label("Fixture")
      credential_fields([:api_key])
      lease_fields([:api_key])
      scopes(["read"])
      default_scopes(["read"])
    end
  end

  actions do
    action :calendar_get_event do
      id("demo.calendar.service.event.get")
      metadata(%{contract: "calendar.v1", operation: "get_event"})
      resource(:calendar)
      verb(:get)
      data_classification(:personal_data)
      label("Get event")
      description("Fetch a fixture.")
      handler(Demo.EventAdapter)
      effect(:read)

      access do
        auth(:user)
        scopes(["read"])
      end

      input do
        field(:calendar_id, :string, required?: true)
        field(:event_id, :string, required?: true)
      end

      output do
        field(:event, :map, required?: true)
      end
    end
  end
end

defmodule Demo.Calendar2 do
  use Jido.Connect

  integration do
    id(:other_calendar)
    name("Other calendar")
    category(:calendar)
  end

  catalog do
    package(:jido_connect)
    metadata(%{version: "1.0.0"})
  end

  auth do
    api_key :user do
      default?(true)
      owner(:app_user)
      subject(:user)
      label("Fixture")
      credential_fields([:api_key])
      lease_fields([:api_key])
      scopes(["read"])
      default_scopes(["read"])
    end
  end

  actions do
    action :calendar_get_event do
      id("other.calendar.service.event.get")
      metadata(%{contract: "calendar.v1", operation: "get_event"})
      resource(:calendar)
      verb(:get)
      data_classification(:personal_data)
      label("Get event")
      description("Fetch a fixture.")
      handler(Demo.EventAdapter)
      effect(:read)

      access do
        auth(:user)
        scopes(["read"])
      end

      input do
        field(:calendar_id, :string, required?: true)
        field(:event_id, :string, required?: true)
      end

      output do
        field(:event, :map, required?: true)
      end
    end
  end
end

defmodule Demo.Adapter do
  def run(%{item_id: id}, _ctx) do
    {:ok, %{item: %{id: id, name: "Notes.txt", kind: "file", parent_ids: [], permissions: nil}}}
  end
end

defmodule Demo.Provider do
  use Jido.Connect

  integration do
    id(:demo_storage)
    name("Demo storage")
    category(:file_storage)
  end

  catalog do
    package(:jido_connect)
    metadata(%{version: "1.0.0"})
  end

  auth do
    api_key :user do
      default?(true)
      owner(:app_user)
      subject(:user)
      label("Fixture")
      credential_fields([:api_key])
      lease_fields([:api_key])
      scopes(["read"])
      default_scopes(["read"])
    end
  end

  actions do
    action :storage_get_item do
      id("demo.storage.item.get")
      metadata(%{contract: "file_storage.v1", operation: "get_item"})
      resource(:file_storage)
      verb(:get)
      data_classification(:personal_data)
      label("Get storage item")
      description("Fetch a fixture.")
      handler(Demo.Adapter)
      effect(:read)

      access do
        auth(:user)
        scopes(["read"])
      end

      input do
        field(:item_id, :string, required?: true)
      end

      output do
        field(:item, :map, required?: true)
      end
    end
  end
end

defmodule Demo.OtherProvider do
  use Jido.Connect

  integration do
    id(:other_storage)
    name("Other storage")
    category(:file_storage)
  end

  catalog do
    package(:jido_connect)
    metadata(%{version: "1.0.0"})
  end

  auth do
    api_key :user do
      default?(true)
      owner(:app_user)
      subject(:user)
      label("Fixture")
      credential_fields([:api_key])
      lease_fields([:api_key])
      scopes(["read"])
      default_scopes(["read"])
    end
  end

  actions do
    action :storage_get_item do
      id("other.storage.item.get")
      metadata(%{contract: "file_storage.v1", operation: "get_item"})
      resource(:file_storage)
      verb(:get)
      data_classification(:personal_data)
      label("Get storage item")
      description("Fetch a fixture.")
      handler(Demo.Adapter)
      effect(:read)

      access do
        auth(:user)
        scopes(["read"])
      end

      input do
        field(:item_id, :string, required?: true)
      end

      output do
        field(:item, :map, required?: true)
      end
    end
  end
end

# Agent definitions. Both select one storage and one calendar action.
# Only aliases and the agent identity change between definitions.
defmodule MyApp.StorageReader do
  use Jido.Agent, name: "storage_reader", plugins: [Jido.Connect.Plugin]
  alias Demo.Provider, as: Files
  alias Demo.Calendar, as: Events

  state do
    schema(Jido.Joi.object(%{}))
  end

  connect do
    binding :calendar, Events do
      actions([Events.Actions.CalendarGetEvent])
    end

    binding :files, Files do
      actions([Files.Actions.StorageGetItem])
    end
  end

  routes do
    signal_source("/reader")

    route "calendar.event.get", Events.Actions.CalendarGetEvent, as: :get_event do
      state(:unchanged)
      reply("calendar.event.found", from: output(:event))
    end

    route "files.get", Files.Actions.StorageGetItem, as: :get_item do
      state(:unchanged)
      reply("files.found", from: output(:item))
    end
  end
end

defmodule MyApp.OtherReader do
  use Jido.Agent, name: "other_reader", plugins: [Jido.Connect.Plugin]
  alias Demo.OtherProvider, as: Files
  alias Demo.Calendar2, as: Events

  state do
    schema(Jido.Joi.object(%{}))
  end

  connect do
    binding :calendar, Events do
      actions([Events.Actions.CalendarGetEvent])
    end

    binding :files, Files do
      actions([Files.Actions.StorageGetItem])
    end
  end

  routes do
    signal_source("/reader")

    route "calendar.event.get", Events.Actions.CalendarGetEvent, as: :get_event do
      state(:unchanged)
      reply("calendar.event.found", from: output(:event))
    end

    route "files.get", Files.Actions.StorageGetItem, as: :get_item do
      state(:unchanged)
      reply("files.found", from: output(:item))
    end
  end
end

# Local host for synthetic accounts. Both actions are read-only.
defmodule Demo.Host do
  @behaviour Jido.Connect.CredentialResolver
  def authorize(%{risk: :read}, _, _, %{credential_ref: "fixture"}), do: :ok
  def authorize(_, _, _, _), do: {:error, :denied}
  @impl true
  def resolve_lease(%{connection: %{credential_ref: "fixture"} = connection}, _op, _params) do
    Jido.Connect.CredentialLease.from_connection(connection, %{api_key: "fixture"},
      expires_at: DateTime.add(DateTime.utc_now(), 60)
    )
  end

  def resolve_lease(_, _, _), do: {:error, Jido.Connect.Error.auth("Fixture only")}

  def ctx(provider) do
    c =
      Jido.Connect.Connection.new!(%{
        id: "fixture/#{provider}",
        provider: provider,
        profile: :user,
        tenant_id: "demo",
        owner_type: :tenant,
        owner_id: "demo",
        credential_ref: "fixture",
        status: :connected,
        scopes: ["read"]
      })

    Jido.Connect.Context.new!(%{
      tenant_id: "demo",
      actor: %{id: "reader", type: :agent},
      connection: c,
      policy: __MODULE__,
      credential_resolver: __MODULE__
    })
  end
end

{:ok, runtime} = Jido.start_link(name: Demo.Local, namespace: "demo/fixture")
# The same caller and signal keys work with both agent definitions.
try do
  for {mod, provider, cal} <- [
        {MyApp.StorageReader, :demo_storage, :demo_calendar},
        {MyApp.OtherReader, :other_storage, :other_calendar}
      ] do
    {:ok, server} = Jido.start_agent(Demo.Local, mod, id: Atom.to_string(provider))
    :ok = Jido.AgentServer.await_ready(server)
    files_context = Demo.Host.ctx(provider)

    result =
      (
        signal = mod.get_item_signal!(%{item_id: "A1"})
        opts = [context: %{connect: %{files: files_context}}]

        {:ok, %{status: :committed, reply: %{type: "files.found", data: item}}} =
          Jido.AgentServer.call(server, signal, opts)

        {item.id, item.name, item.kind}
      )

    {"A1", "Notes.txt", "file"} = result
    event_signal = mod.get_event_signal!(%{calendar_id: "c2", event_id: "e7"})

    {:ok,
     %{
       status: :committed,
       reply: %{
         type: "calendar.event.found",
         data: %{id: "e7", calendar_id: "c2", title: "Office closed", end_date: "2027-01-02"}
       }
     }} =
      Jido.AgentServer.call(server, event_signal,
        context: %{connect: %{calendar: Demo.Host.ctx(cal)}}
      )

    IO.puts("PASS #{cal} calendar reply with the same plugin")
    IO.puts("PASS #{provider} same storage signal, input and reply")
  end
after
  Supervisor.stop(runtime)
end
