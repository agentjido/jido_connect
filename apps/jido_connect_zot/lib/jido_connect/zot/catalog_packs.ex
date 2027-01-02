defmodule Jido.Connect.Zot.CatalogPacks do
  @moduledoc "Read-only and upload catalog packs for Zot."
  alias Jido.Connect.Catalog.Pack
  @read ~w(zot.registry.ping zot.repository.list zot.tag.list zot.image.inspect)

  def all, do: [readonly(), upload()]

  def readonly do
    Pack.new!(%{
      id: :zot_readonly,
      label: "Zot read-only",
      filters: %{provider: :zot},
      allowed_tools: @read
    })
  end

  def upload do
    Pack.new!(%{
      id: :zot_upload,
      label: "Zot image upload",
      filters: %{provider: :zot},
      allowed_tools: @read ++ ["zot.image.push"]
    })
  end
end
