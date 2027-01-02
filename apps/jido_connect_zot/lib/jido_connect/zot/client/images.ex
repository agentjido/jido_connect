defmodule Jido.Connect.Zot.Client.Images do
  @moduledoc false
  alias Jido.Connect.Zot.Client.{Paths, Transport}
  alias Jido.Connect.Zot.OciLayout

  @metadata_limit 4_194_304
  @config_fields ~w(architecture os os.version os.features variant created author)
  @runtime_fields ~w(User ExposedPorts Entrypoint Cmd WorkingDir Labels StopSignal Volumes)
  @history_fields ~w(created author empty_layer)
  @max_platforms 1000
  @descriptor_fields ~w(config subject layers manifests blobs)

  def inspect(runtime, input) do
    with :ok <- Paths.repository(input[:repository]),
         :ok <- Paths.reference(Map.get(input, :reference, "latest")),
         {:ok, response} <-
           manifest(runtime, input.repository, Map.get(input, :reference, "latest")),
         {:ok, %{"schemaVersion" => 2} = body} <- Transport.json(response),
         type = body["mediaType"] || response_type(response),
         digest = hash(response.body),
         :ok <- requested_digest(Map.get(input, :reference), digest),
         {:ok, config, platforms} <- image_details(runtime, input.repository, type, body) do
      {kept, omitted} = Enum.split(platforms, @max_platforms)

      {:ok,
       %{
         digest: digest,
         media_type: type,
         manifest: body |> without_embedded_data() |> public(),
         config: public_config(config),
         platforms: public(kept)
       }
       |> put_present(:platforms_truncated, if(omitted != [], do: length(omitted)))}
    else
      {:ok, _} -> Transport.invalid_response()
      {:error, _} = error -> error
    end
  end

  defp manifest(runtime, repo, reference) do
    types = Enum.join(OciLayout.manifest_types() ++ OciLayout.index_types(), ", ")

    Transport.request(runtime, :get, "/v2/#{repo}/manifests/#{reference}",
      headers: [{"accept", types}],
      max_body: @metadata_limit
    )
    |> Transport.expect([200], :get)
  end

  defp image_details(runtime, repo, type, %{"config" => %{"digest" => digest}}) do
    if type in OciLayout.manifest_types() do
      with :ok <- Paths.digest(digest),
           {:ok, response} <-
             Transport.request(runtime, :get, "/v2/#{repo}/blobs/#{digest}",
               max_body: @metadata_limit
             )
             |> Transport.expect([200], :get),
           true <- hash(response.body) == digest,
           {:ok, config} <- Transport.json(response) do
        {:ok, config, []}
      else
        false -> Transport.invalid_response()
        error -> error
      end
    else
      Transport.invalid_response()
    end
  end

  defp image_details(_runtime, _repo, type, %{"manifests" => manifests})
       when is_list(manifests) do
    if type in OciLayout.index_types() and Enum.all?(manifests, &is_map/1),
      do:
        {:ok, %{},
         Enum.map(manifests, &Map.take(&1, ["digest", "mediaType", "size", "platform"]))},
      else: Transport.invalid_response()
  end

  defp image_details(_, _, _, _), do: Transport.invalid_response()

  def push(runtime, repo, tag, graph) do
    # The layout lists the root last; it is published once, by tag, after its children.
    children = Enum.reject(graph.manifests, &(&1.digest == graph.root.digest))

    with {:ok, counts} <- upload_blobs(runtime, repo, graph.blobs),
         :ok <- publish_manifests(runtime, repo, children),
         :ok <- put_manifest(runtime, repo, tag, graph.root) do
      {:ok,
       Map.merge(counts, %{
         repository: repo,
         tag: tag,
         digest: graph.root.digest,
         media_type: graph.root.media_type
       })}
    end
  end

  defp upload_blobs(runtime, repo, blobs) do
    Enum.reduce_while(blobs, {:ok, %{uploaded_blobs: 0, skipped_blobs: 0}}, fn blob,
                                                                               {:ok, counts} ->
      case upload_blob(runtime, repo, blob) do
        {:ok, key} -> {:cont, {:ok, Map.update!(counts, key, &(&1 + 1))}}
        error -> {:halt, error}
      end
    end)
  end

  defp upload_blob(runtime, repo, blob) do
    with {:ok, response} <-
           Transport.request(runtime, :head, "/v2/#{repo}/blobs/#{blob.digest}")
           |> Transport.expect([200, 404], :head) do
      if response.status == 200 do
        {:ok, :skipped_blobs}
      else
        with {:ok, response} <-
               Transport.request(runtime, :post, "/v2/#{repo}/blobs/uploads/", body: "")
               |> Transport.expect([202], :post),
             {:ok, location} <- upload_location(runtime, repo, response),
             {:ok, _} <-
               Transport.request(runtime, :put, with_digest(location, blob.digest),
                 headers: [
                   {"content-type", "application/octet-stream"},
                   {"content-length", to_string(blob.size)}
                 ],
                 body: File.stream!(blob.path, 65_536)
               )
               |> Transport.expect([201], :put) do
          {:ok, :uploaded_blobs}
        end
      end
    end
  end

  defp upload_location(runtime, repo, response) do
    with {:ok, base_url, _, _} <- Transport.credentials(runtime),
         [location] <- Req.Response.get_header(response, "location"),
         uri = URI.merge(base_url <> "/", location),
         base = URI.parse(base_url),
         true <- uri.scheme == base.scheme and uri.host == base.host and uri.port == base.port,
         true <- is_nil(uri.userinfo) and is_nil(uri.fragment),
         prefix = "/v2/#{repo}/blobs/uploads/",
         true <- String.starts_with?(uri.path || "", prefix),
         session = String.replace_prefix(uri.path, prefix, ""),
         true <- Regex.match?(~r/\A[a-zA-Z0-9_-]+\z/, session) do
      {:ok, URI.to_string(uri)}
    else
      _ -> Transport.invalid_response()
    end
  end

  defp with_digest(url, digest), do: Jido.Connect.Http.url_with_query(url, digest: digest)

  defp publish_manifests(runtime, repo, manifests) do
    Enum.reduce_while(manifests, :ok, fn item, :ok ->
      case put_manifest(runtime, repo, item.digest, item) do
        :ok -> {:cont, :ok}
        error -> {:halt, error}
      end
    end)
  end

  defp put_manifest(runtime, repo, reference, item) do
    with {:ok, _} <-
           Transport.request(runtime, :put, "/v2/#{repo}/manifests/#{reference}",
             headers: [
               {"content-type", item.media_type},
               {"content-length", to_string(item.size)}
             ],
             body: item.body
           )
           |> Transport.expect([201], :put),
         do: :ok
  end

  defp public(value),
    do:
      Jido.Connect.Sanitizer.sanitize(value, :transport,
        max_depth: 12,
        max_binary: 4096,
        max_collection: 1000
      )

  # A descriptor may embed its content as Base64 `data` (OCI descriptor spec),
  # which would expose the raw config that public_config/1 redacts.
  defp without_embedded_data(body) do
    Enum.reduce(@descriptor_fields, body, fn key, acc ->
      case acc do
        %{^key => descriptors} when is_list(descriptors) ->
          Map.put(acc, key, Enum.map(descriptors, &drop_data/1))

        %{^key => descriptor} ->
          Map.put(acc, key, drop_data(descriptor))

        _ ->
          acc
      end
    end)
  end

  defp drop_data(descriptor) when is_map(descriptor), do: Map.delete(descriptor, "data")
  defp drop_data(descriptor), do: descriptor

  # Image configs often carry secrets in Env values, build history commands, and
  # legacy container_config, so return only allowlisted fields and Env names.
  defp public_config(config) do
    config
    |> Map.take(@config_fields)
    |> put_present("config", runtime_config(config["config"]))
    |> put_present("rootfs", rootfs(config["rootfs"]))
    |> put_present("history", history(config["history"]))
    |> public()
  end

  defp runtime_config(runtime) when is_map(runtime),
    do: runtime |> Map.take(@runtime_fields) |> put_present("Env", env_names(runtime["Env"]))

  defp runtime_config(_runtime), do: nil

  defp env_names(env) when is_list(env) do
    for entry <- env, is_binary(entry) do
      (entry |> String.split("=", parts: 2) |> hd()) <> "=[redacted]"
    end
  end

  defp env_names(_env), do: nil

  defp rootfs(rootfs) when is_map(rootfs), do: Map.take(rootfs, ["type", "diff_ids"])
  defp rootfs(_rootfs), do: nil

  defp history(entries) when is_list(entries),
    do: for(entry when is_map(entry) <- entries, do: Map.take(entry, @history_fields))

  defp history(_entries), do: nil

  defp put_present(map, _key, nil), do: map
  defp put_present(map, key, value), do: Map.put(map, key, value)

  defp response_type(response) do
    case Req.Response.get_header(response, "content-type") do
      [type | _] -> type |> String.split(";") |> hd() |> String.trim()
      _ -> nil
    end
  end

  defp requested_digest("sha256:" <> _ = requested, actual),
    do: if(requested == actual, do: :ok, else: Transport.invalid_response())

  defp requested_digest(_, _), do: :ok
  defp hash(bytes), do: "sha256:" <> Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)
end
