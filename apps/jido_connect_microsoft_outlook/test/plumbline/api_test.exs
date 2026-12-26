defmodule JidoConnectMicrosoftOutlook.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.MicrosoftOutlook.Attachment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachment_id: :required,
            content_type: :optional,
            is_inline: :optional,
            metadata: :optional,
            name: :optional,
            size: :optional
    @type t() :: %Jido.Connect.MicrosoftOutlook.Attachment{
            attachment_id: binary(),
            content_type: binary() | nil | nil,
            is_inline: boolean(),
            metadata: map(),
            name: binary() | nil | nil,
            size: integer() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOutlook.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec metadata() :: Jido.Connect.Catalog.Pack.t()
    @spec send() :: Jido.Connect.Catalog.Pack.t()
    @spec triage() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.MicrosoftOutlook.Folder do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct child_folder_count: :optional,
            display_name: :required,
            folder_id: :required,
            metadata: :optional,
            parent_folder_id: :optional,
            total_item_count: :optional,
            unread_item_count: :optional,
            well_known_name: :optional
    @type t() :: %Jido.Connect.MicrosoftOutlook.Folder{
            child_folder_count: integer() | nil | nil,
            display_name: binary(),
            folder_id: binary(),
            metadata: map(),
            parent_folder_id: binary() | nil | nil,
            total_item_count: integer() | nil | nil,
            unread_item_count: integer() | nil | nil,
            well_known_name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOutlook.Message do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachments: :optional,
            bcc_recipients: :optional,
            body_preview: :optional,
            body_summary: :optional,
            cc_recipients: :optional,
            conversation_id: :optional,
            folders: :optional,
            from: :optional,
            has_attachments: :optional,
            importance: :optional,
            internet_message_id: :optional,
            is_draft: :optional,
            is_read: :optional,
            message_id: :required,
            metadata: :optional,
            received_date_time: :optional,
            sender: :optional,
            sent_date_time: :optional,
            subject: :optional,
            to_recipients: :optional
    @type t() :: %Jido.Connect.MicrosoftOutlook.Message{
            attachments: [map()],
            bcc_recipients: [map()],
            body_preview: binary() | nil | nil,
            body_summary: map(),
            cc_recipients: [map()],
            conversation_id: binary() | nil | nil,
            folders: [binary()],
            from: map() | nil | nil,
            has_attachments: boolean() | nil | nil,
            importance: binary() | nil | nil,
            internet_message_id: binary() | nil | nil,
            is_draft: boolean() | nil | nil,
            is_read: boolean() | nil | nil,
            message_id: binary(),
            metadata: map(),
            received_date_time: binary() | nil | nil,
            sender: map() | nil | nil,
            sent_date_time: binary() | nil | nil,
            subject: binary() | nil | nil,
            to_recipients: [map()]
          }
  end

  public_api Jido.Connect.MicrosoftOutlook.Normalizer do
    @spec attachment(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOutlook.Attachment.t()}
    @spec folder(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftOutlook.Folder.t()}
    @spec message(map()) :: {:error, term()} | {:ok, Jido.Connect.MicrosoftOutlook.Message.t()}
    @spec normalize_list([map()], (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, [struct()]}
    @spec page(map(), (map() -> {:error, term()} | {:ok, struct()})) ::
            {:error, term()} | {:ok, %{items: [struct()], next_link: String.t() | nil}}
    @spec recipient(map()) ::
            {:error, term()} | {:ok, Jido.Connect.MicrosoftOutlook.Recipient.t()}
  end

  public_api Jido.Connect.MicrosoftOutlook.Privacy do
    @function message_content_fields: 0
    @function personal_data_fields: 0
    @function raw_body_key?: 1
  end

  public_api Jido.Connect.MicrosoftOutlook.Recipient do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct address: :optional, metadata: :optional, name: :optional
    @type t() :: %Jido.Connect.MicrosoftOutlook.Recipient{
            address: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil
          }
  end

  public_api Jido.Connect.MicrosoftOutlook.ScopeResolver do
    @spec required_scopes(map(), map(), map()) :: [String.t()]
  end

  public_api Jido.Connect.MicrosoftOutlook do
    @function metadata_pack: 0
    @function send_pack: 0
    @function triage_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
