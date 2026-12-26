defmodule JidoConnectNotion.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Notion.Block do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived: :optional,
            bookmark: :optional,
            bulleted_list_item: :optional,
            callout: :optional,
            children: :optional,
            code: :optional,
            created_time: :optional,
            divider: :optional,
            embed: :optional,
            file: :optional,
            has_children: :optional,
            heading: :optional,
            id: :required,
            image: :optional,
            in_trash: :optional,
            last_edited_time: :optional,
            metadata: :optional,
            numbered_list_item: :optional,
            paragraph: :optional,
            parent: :optional,
            quote: :optional,
            rich_text: :optional,
            table: :optional,
            table_row: :optional,
            to_do: :optional,
            toggle: :optional,
            type: :optional,
            unsupported: :optional
    @type t() :: %Jido.Connect.Notion.Block{
            archived: boolean(),
            bookmark: map() | nil | nil,
            bulleted_list_item: map() | nil | nil,
            callout: map() | nil | nil,
            children: [map()],
            code: map() | nil | nil,
            created_time: binary() | nil | nil,
            divider: map() | nil | nil,
            embed: map() | nil | nil,
            file: map() | nil | nil,
            has_children: boolean(),
            heading: map() | nil | nil,
            id: binary(),
            image: map() | nil | nil,
            in_trash: boolean() | nil | nil,
            last_edited_time: binary() | nil | nil,
            metadata: map(),
            numbered_list_item: map() | nil | nil,
            paragraph: map() | nil | nil,
            parent: map() | nil | nil,
            quote: map() | nil | nil,
            rich_text: [map()],
            table: map() | nil | nil,
            table_row: map() | nil | nil,
            to_do: map() | nil | nil,
            toggle: map() | nil | nil,
            type: binary() | nil | nil,
            unsupported: map() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Notion.Client.Blocks do
    @spec append_block_children(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec archive_block(String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_block_children(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec retrieve_block(String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_block(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Comments do
    @spec create_comment(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_comments(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Databases do
    @spec get_database(String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec query_database(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Pages do
    @spec create_page(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_page(String.t(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_page(String.t(), map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Response do
    @spec handle_block_children_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_block_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_comment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_database_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_page_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_query_database_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_search_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Search do
    @spec search(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Notion.Client.Transport do
    @spec base_url() :: String.t()
    @spec handle_error_response(term()) :: {:error, Jido.Connect.Error.ProviderError.t()}
    @spec invalid_success_response(String.t(), term()) ::
            {:error, Jido.Connect.Error.ProviderError.t()}
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Notion.Client do
    @function append_block_children: 3
    @function archive_block: 2
    @function create_comment: 2
    @function create_page: 2
    @function get_database: 2
    @function get_page: 2
    @function list_block_children: 3
    @function list_comments: 2
    @function query_database: 3
    @function retrieve_block: 2
    @function search: 2
    @function update_block: 3
    @function update_page: 3
  end

  public_api Jido.Connect.Notion.Comment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct created_by: :optional,
            created_time: :optional,
            discussion_id: :optional,
            id: :required,
            last_edited_time: :optional,
            metadata: :optional,
            parent: :optional,
            rich_text: :optional
    @type t() :: %Jido.Connect.Notion.Comment{
            created_by: map() | nil | nil,
            created_time: binary() | nil | nil,
            discussion_id: binary() | nil | nil,
            id: binary(),
            last_edited_time: binary() | nil | nil,
            metadata: map(),
            parent: map() | nil | nil,
            rich_text: [map()]
          }
  end

  public_api Jido.Connect.Notion.Database do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct cover: :optional,
            created_time: :optional,
            description: :optional,
            icon: :optional,
            id: :required,
            is_inline: :optional,
            last_edited_time: :optional,
            metadata: :optional,
            parent: :optional,
            properties: :optional,
            public_url: :optional,
            title: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Notion.Database{
            cover: map() | nil | nil,
            created_time: binary() | nil | nil,
            description: [map()],
            icon: map() | nil | nil,
            id: binary(),
            is_inline: boolean() | nil | nil,
            last_edited_time: binary() | nil | nil,
            metadata: map(),
            parent: map() | nil | nil,
            properties: map(),
            public_url: binary() | nil | nil,
            title: [map()],
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.File do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct expiry_time: :optional,
            metadata: :optional,
            name: :optional,
            type: :required,
            url: :optional
    @type t() :: %Jido.Connect.Notion.File{
            expiry_time: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            type: binary(),
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.Normalizer do
    @spec block(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Block.t()}
    @spec comment(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Comment.t()}
    @spec database(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Database.t()}
    @spec file(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.File.t()}
    @spec page(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Page.t()}
    @spec pagination(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Pagination.t()}
    @spec parent_ref(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.ParentRef.t()}
    @spec property(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.Property.t()}
    @spec rich_text(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.RichText.t()}
    @spec rich_text_list([map()]) :: {:error, term()} | {:ok, [Jido.Connect.Notion.RichText.t()]}
    @spec user(map()) :: {:error, term()} | {:ok, Jido.Connect.Notion.User.t()}
  end

  public_api Jido.Connect.Notion.Page do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct archived: :optional,
            children: :optional,
            cover: :optional,
            created_time: :optional,
            icon: :optional,
            id: :required,
            in_trash: :optional,
            last_edited_time: :optional,
            metadata: :optional,
            parent: :optional,
            properties: :optional,
            public_url: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Notion.Page{
            archived: boolean(),
            children: [map()],
            cover: map() | nil | nil,
            created_time: binary() | nil | nil,
            icon: map() | nil | nil,
            id: binary(),
            in_trash: boolean() | nil | nil,
            last_edited_time: binary() | nil | nil,
            metadata: map(),
            parent: map() | nil | nil,
            properties: map(),
            public_url: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.Pagination do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct has_more: :optional, metadata: :optional, next_cursor: :optional
    @type t() :: %Jido.Connect.Notion.Pagination{
            has_more: boolean(),
            metadata: map(),
            next_cursor: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.ParentRef do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct block_id: :optional,
            database_id: :optional,
            metadata: :optional,
            page_id: :optional,
            type: :required,
            workspace: :optional
    @type t() :: %Jido.Connect.Notion.ParentRef{
            block_id: binary() | nil | nil,
            database_id: binary() | nil | nil,
            metadata: map(),
            page_id: binary() | nil | nil,
            type: binary(),
            workspace: boolean() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.Property do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct checkbox: :optional,
            date: :optional,
            email: :optional,
            files: :optional,
            formula: :optional,
            id: :optional,
            metadata: :optional,
            multi_select: :optional,
            name: :optional,
            number: :optional,
            people: :optional,
            phone_number: :optional,
            relation: :optional,
            rich_text: :optional,
            rollup: :optional,
            select: :optional,
            status: :optional,
            title: :optional,
            type: :optional,
            url: :optional
    @type t() :: %Jido.Connect.Notion.Property{
            checkbox: boolean() | nil | nil,
            date: map() | nil | nil,
            email: binary() | nil | nil,
            files: [map()],
            formula: map() | nil | nil,
            id: binary() | nil | nil,
            metadata: map(),
            multi_select: [map()],
            name: binary() | nil | nil,
            number: nil | nil | number(),
            people: [map()],
            phone_number: binary() | nil | nil,
            relation: [map()],
            rich_text: [map()],
            rollup: map() | nil | nil,
            select: map() | nil | nil,
            status: map() | nil | nil,
            title: [map()],
            type: binary() | nil | nil,
            url: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion.RichText do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct annotations: :optional,
            equation: :optional,
            href: :optional,
            mention: :optional,
            metadata: :optional,
            plain_text: :optional,
            text: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Notion.RichText{
            annotations: map() | nil | nil,
            equation: map() | nil | nil,
            href: binary() | nil | nil,
            mention: map() | nil | nil,
            metadata: map(),
            plain_text: binary() | nil | nil,
            text: map() | nil | nil,
            type: binary()
          }
  end

  public_api Jido.Connect.Notion.ScopeResolver do
    @spec required_scopes(term(), term(), term()) :: [String.t()]
  end

  public_api Jido.Connect.Notion.User do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct avatar_url: :optional,
            bot: :optional,
            id: :required,
            metadata: :optional,
            name: :optional,
            person: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Notion.User{
            avatar_url: binary() | nil | nil,
            bot: map() | nil | nil,
            id: binary(),
            metadata: map(),
            name: binary() | nil | nil,
            person: map() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Notion do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
