defmodule Jido.Connect.Zot.OciLayout do
  @moduledoc "Validates SHA-256 OCI image layouts before any registry writes."
  alias Jido.Connect.Error
  alias Jido.Connect.Zot.Client.Paths

  @metadata_limit 4_194_304
  @max_objects 4096
  @max_visits 16_384
  @manifest_types [
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json"
  ]
  @index_types [
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json"
  ]

  def manifest_types, do: @manifest_types
  def index_types, do: @index_types

  def load(root, source_tag \\ nil, expected_digest \\ nil)

  def load(root, source_tag, expected_digest) when is_binary(root) do
    with :ok <- directory(root),
         :ok <- directory(Path.join(root, "blobs")),
         :ok <- directory(Path.join(root, "blobs/sha256")),
         {:ok, %{"imageLayoutVersion" => "1.0.0"}} <- read_json(Path.join(root, "oci-layout")),
         {:ok, %{"schemaVersion" => 2, "manifests" => descriptors}} <-
           read_json(Path.join(root, "index.json")),
         {:ok, selected} <- select(descriptors, source_tag),
         :ok <- approved(selected, expected_digest),
         {:ok, state, item} <-
           visit(root, selected, %{seen: %{}, visits: 0, blobs: %{}, manifests: []}, 0, :manifest) do
      {:ok,
       %{
         root: item,
         blobs: Map.values(state.blobs) |> Enum.sort_by(& &1.digest),
         manifests: state.manifests
       }}
    else
      {:error, %Error.ValidationError{reason: :source_digest_mismatch}} = error -> error
      _ -> invalid()
    end
  rescue
    _ in [File.Error, ArgumentError] -> invalid()
  end

  def load(_, _, _), do: invalid()

  # Reject an unapproved root before reading or hashing any layout content.
  defp approved(_selected, nil), do: :ok
  defp approved(%{"digest" => digest}, digest), do: :ok

  defp approved(_selected, _expected),
    do:
      {:error,
       Error.validation("OCI source no longer matches the approved digest",
         reason: :source_digest_mismatch,
         subject: :expected_digest
       )}

  defp select([one], nil), do: {:ok, one}

  defp select(descriptors, tag) when is_list(descriptors) and is_binary(tag) do
    case Enum.filter(descriptors, fn d -> source_tag(d) == tag end) do
      [one] -> {:ok, one}
      _ -> invalid()
    end
  end

  defp select(_, _), do: invalid()

  defp source_tag(%{"annotations" => annotations}) when is_map(annotations),
    do: annotations["org.opencontainers.image.ref.name"]

  defp source_tag(_), do: nil

  # Every descriptor, repeated or not, counts against the visit limit, and the
  # seen check runs before any file is read so repeats are never re-hashed.
  defp visit(root, descriptor, state, depth, kind) when depth <= 32 do
    state = %{state | visits: state.visits + 1}

    with true <- state.visits <= @max_visits,
         {:ok, digest, size, media_type} <- descriptor_fields(descriptor),
         true <- kind == :blob or media_type in (@manifest_types ++ @index_types) do
      case Map.fetch(state.seen, {kind, digest}) do
        {:ok, item} -> repeated(state, item, size, media_type, kind)
        :error -> visit_new(root, state, depth, kind, digest, size, media_type)
      end
    else
      _ -> invalid()
    end
  end

  defp visit(_, _, _, _, _), do: invalid()

  # Blob uploads ignore media type, so only manifests must repeat it exactly.
  defp repeated(state, %{size: size} = item, size, media_type, kind)
       when kind == :blob or item.media_type == media_type,
       do: {:ok, state, item}

  defp repeated(_state, _item, _size, _media_type, _kind), do: invalid()

  defp visit_new(root, state, depth, kind, digest, size, media_type) do
    with true <- map_size(state.seen) < @max_objects,
         {:ok, item} <- descriptor_file(root, digest, size, media_type) do
      state = %{state | seen: Map.put(state.seen, {kind, digest}, item)}

      case kind do
        :blob -> {:ok, %{state | blobs: Map.put(state.blobs, digest, item)}, item}
        :manifest -> visit_manifest(root, item, state, depth)
      end
    else
      _ -> invalid()
    end
  end

  defp visit_manifest(root, item, state, depth) do
    with {:ok, %{"schemaVersion" => 2} = body, bytes} <- read_document(item.path),
         true <- byte_size(bytes) == item.size and bytes_digest(bytes) == item.digest,
         true <- Map.get(body, "mediaType", item.media_type) == item.media_type,
         {:ok, children, kind} <- children(item.media_type, body),
         {:ok, state} <- visit_children(root, children, state, depth + 1, kind) do
      item = Map.put(item, :body, bytes)
      {:ok, %{state | manifests: state.manifests ++ [item]}, item}
    else
      _ -> invalid()
    end
  end

  defp children(type, %{"config" => config, "layers" => layers})
       when type in @manifest_types and is_map(config) and is_list(layers),
       do: {:ok, [config | layers], :blob}

  defp children(type, %{"manifests" => manifests})
       when type in @index_types and is_list(manifests) and manifests != [],
       do: {:ok, manifests, :manifest}

  defp children(_, _), do: invalid()

  defp visit_children(root, children, state, depth, kind) do
    Enum.reduce_while(children, {:ok, state}, fn child, {:ok, state} ->
      case visit(root, child, state, depth, kind) do
        {:ok, state, _} -> {:cont, {:ok, state}}
        error -> {:halt, error}
      end
    end)
  end

  defp descriptor_fields(%{"digest" => digest, "size" => size, "mediaType" => media_type})
       when is_integer(size) and size >= 0 and is_binary(media_type) do
    with :ok <- Paths.digest(digest), do: {:ok, digest, size, media_type}
  end

  defp descriptor_fields(_), do: invalid()

  defp descriptor_file(root, "sha256:" <> hash = digest, size, media_type) do
    path = Path.join([root, "blobs", "sha256", hash])

    with {:ok, %{type: :regular, size: ^size}} <- File.lstat(path),
         true <- file_digest(path) == digest do
      {:ok, %{path: path, digest: digest, size: size, media_type: media_type}}
    else
      _ -> invalid()
    end
  end

  def file_digest(path) do
    path
    |> File.stream!(65_536)
    |> Enum.reduce(:crypto.hash_init(:sha256), &:crypto.hash_update(&2, &1))
    |> :crypto.hash_final()
    |> then(&("sha256:" <> Base.encode16(&1, case: :lower)))
  end

  defp directory(path) do
    case File.lstat(path) do
      {:ok, %{type: :directory}} -> :ok
      _ -> invalid()
    end
  end

  defp bytes_digest(bytes),
    do: "sha256:" <> Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)

  defp read_json(path) do
    case read_document(path) do
      {:ok, value, _bytes} -> {:ok, value}
      error -> error
    end
  end

  defp read_document(path) do
    with {:ok, %{type: :regular, size: size}} when size <= @metadata_limit <- File.lstat(path),
         {:ok, binary} <- File.read(path),
         true <- byte_size(binary) <= @metadata_limit,
         {:ok, value} when is_map(value) <- Jason.decode(binary) do
      {:ok, value, binary}
    else
      _ -> invalid()
    end
  end

  defp invalid do
    {:error,
     Error.validation("Invalid or incomplete OCI image layout",
       reason: :invalid_oci_layout,
       subject: :source_ref
     )}
  end
end
