defmodule Jido.Connect.Trello.Previews.ListCreate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do: Support.build("list.create", input, [:name, :position])
end

defmodule Jido.Connect.Trello.Previews.ListUpdate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do: Support.build("list.update", input, [:id, :name])
end

defmodule Jido.Connect.Trello.Previews.ListMove do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do: Support.build("list.move", input, [:id, :position])
end

defmodule Jido.Connect.Trello.Previews.ListArchive do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do: Support.build("list.archive", input, [:id])
end
