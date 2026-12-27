defmodule Jido.Connect.Zot.Handlers.Actions.PushImage do
  @moduledoc false
  alias Jido.Connect.{Data, Error}
  alias Jido.Connect.Zot.{Client.Images, Client.Paths, Client.Transport, OciLayout}

  def run(input, runtime) do
    with :ok <- Transport.unexpired(runtime),
         {:ok, _, _, _} <- Transport.credentials(runtime),
         :ok <- Paths.repository(input[:repository]),
         :ok <- Paths.tag(input[:tag]),
         :ok <- Paths.digest(input[:expected_digest]),
         {:ok, source} <- source(runtime, input[:source_ref]),
         {:ok, graph} <- OciLayout.load(source, input[:source_tag], input.expected_digest) do
      Images.push(runtime, input.repository, input.tag, graph)
    end
  rescue
    # Blob files are streamed lazily during upload; a source removed after
    # validation raises File.Error from the request body stream.
    _ in File.Error ->
      {:error,
       Error.validation("OCI source is no longer readable",
         reason: :invalid_oci_layout,
         subject: :source_ref
       )}
  end

  defp source(%{context: %{metadata: metadata}}, ref) when is_binary(ref) do
    sources = Data.get(metadata, :zot_sources, %{})

    case sources do
      %{^ref => path} when is_binary(path) -> {:ok, path}
      _ -> unknown_source()
    end
  end

  defp source(_, _), do: unknown_source()

  defp unknown_source,
    do:
      {:error,
       Error.validation("Host has not mapped this OCI source reference",
         reason: :unknown_source,
         subject: :source_ref
       )}
end
