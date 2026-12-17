# Read one local Drive fixture and load one reviewed Jido AI tool.
# Use a new Mix process on Jido Connect V3 at d69c98f0.
# See README.md in this directory for commands and expected results.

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

# Only this test agent and file may use the fixture.
defmodule MyApp.FilesHost do
  @behaviour Jido.Connect.CredentialResolver
  alias Jido.Connect.{Connection, Context, CredentialLease}

  def connection do
    provider = :google_drive

    Connection.new!(%{
      id: "fixture/#{provider}",
      provider: provider,
      profile: :user,
      tenant_id: "demo",
      owner_type: :tenant,
      owner_id: "demo",
      credential_ref: "fixture",
      status: :connected,
      scopes: ["https://www.googleapis.com/auth/drive.metadata.readonly"]
    })
  end

  def authorize(
        %{id: "google.drive.file.get"},
        %{file_id: "A1"},
        %Context{tenant_id: "demo", actor: %{id: "reader"}},
        %{provider: :google_drive}
      ),
      do: :ok

  def authorize(_, _, _, _), do: {:error, :target_not_allowed}

  @impl true
  def resolve_lease(
        %Context{connection: %{credential_ref: "fixture", provider: :google_drive} = c},
        "google.drive.file.get",
        %{file_id: "A1"}
      ) do
    CredentialLease.from_connection(c, %{access_token: "stub"},
      expires_at: DateTime.add(DateTime.utc_now(), 60)
    )
  end

  def resolve_lease(_, _, _), do: {:error, Jido.Connect.Error.auth("Denied")}

  def fixture(conn) do
    "GET" = conn.method
    "/v3/files/A1" = conn.request_path
    Req.Test.json(conn, %{"id" => "A1", "name" => "Notes.txt", "mimeType" => "text/plain"})
  end
end

Application.put_env(:jido_connect_google_drive, :google_drive_api_base_url, "https://drive.test")
Application.put_env(:jido_connect_google, :google_req_options, plug: &MyApp.FilesHost.fixture/1)
{:ok, runtime} = Jido.start_link(name: MyApp.Test, namespace: "files/test")
{:ok, server} = Jido.start_agent(MyApp.Test, MyApp.FileReader, id: "example")
:ok = Jido.AgentServer.await_ready(server)
connection = MyApp.FilesHost.connection()

files_context =
  Jido.Connect.Context.new!(%{
    tenant_id: "demo",
    actor: %{id: "reader", type: :agent},
    connection: connection,
    policy: MyApp.FilesHost,
    credential_resolver: MyApp.FilesHost
  })

try do
  signal = MyApp.FileReader.get_file_signal!(%{file_id: "A1"})
  opts = [context: %{connect: %{files: files_context}}]

  {:ok, %{status: :committed, reply: %{data: file}}} =
    Jido.AgentServer.call(server, signal, opts)

  "Notes.txt" = file.name
  IO.puts("Drive reply · #{file.name}")
after
  Supervisor.stop(runtime)
end

# The host can expose this one read to a model separately.
pack =
  Jido.Connect.Catalog.Pack.new!(%{
    id: :file_reader,
    allowed_tools: [{:google_drive, :action, "google.drive.file.get"}]
  })

{:ok, source} = Jido.Connect.AI.CatalogToolSource.new(Jido.Connect.Google.Drive, pack)
{:ok, [tool]} = Jido.AI.ToolSource.load(%{jido_ai_tool_sources: [source]})
"google_drive_file_get" = tool.name
IO.puts("Reviewed AI tool · #{tool.name}")
