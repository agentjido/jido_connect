defmodule Jido.Connect.Trello.Previews.ChecklistCreate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do:
      Support.build("checklist.create", input, [
        :card_id,
        :name,
        :position
      ])
end

defmodule Jido.Connect.Trello.Previews.ChecklistUpdate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview
  @spec preview(map(), map()) :: map()
  def preview(input, _context),
    do:
      Support.build("checklist.update", input, [
        :card_id,
        :checklist_id,
        :name,
        :position
      ])
end

defmodule Jido.Connect.Trello.Previews.ChecklistItemCreate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview

  @spec preview(map(), map()) :: map()
  def preview(input, _context) do
    Support.build("checklist.item.create", input, [
      :card_id,
      :checklist_id,
      {:characters, :text, :text_characters},
      :position
    ])
  end
end

defmodule Jido.Connect.Trello.Previews.ChecklistItemUpdate do
  @moduledoc false
  alias Jido.Connect.Trello.Previews.Support

  @behaviour Jido.Connect.ActionPreview

  @spec preview(map(), map()) :: map()
  def preview(input, _context) do
    Support.build("checklist.item.update", input, [
      :card_id,
      :checklist_id,
      :item_id,
      {:characters, :text, :text_characters},
      :checked,
      :position
    ])
  end
end
