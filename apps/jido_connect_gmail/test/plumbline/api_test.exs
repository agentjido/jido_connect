defmodule JidoConnectGmail.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Gmail.Attachment do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachment_id: :optional, data: :optional, metadata: :optional, size: :optional
    @type t() :: %Jido.Connect.Gmail.Attachment{
            attachment_id: binary() | nil | nil,
            data: binary() | nil | nil,
            metadata: map(),
            size: integer()
          }
  end

  public_api Jido.Connect.Gmail.AttachmentContent do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachment_id: :optional,
            content_id: :optional,
            data: :required,
            disposition: :optional,
            filename: :optional,
            history_id: :optional,
            message_id: :required,
            metadata: :optional,
            mime_type: :optional,
            part_id: :required,
            size: :required,
            thread_id: :optional
    @type t() :: %Jido.Connect.Gmail.AttachmentContent{
            attachment_id: binary() | nil | nil,
            content_id: binary() | nil | nil,
            data: binary(),
            disposition: binary() | nil | nil,
            filename: binary() | nil | nil,
            history_id: binary() | nil | nil,
            message_id: binary(),
            metadata: map(),
            mime_type: binary() | nil | nil,
            part_id: binary(),
            size: integer(),
            thread_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Gmail.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec content() :: Jido.Connect.Catalog.Pack.t()
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec metadata() :: Jido.Connect.Catalog.Pack.t()
    @spec send() :: Jido.Connect.Catalog.Pack.t()
    @spec triage() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Gmail.Client.Content do
    @spec get_attachment_content(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_message_content(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_thread_content(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Gmail.Client.Params do
    @spec batch_delete_messages_body(map()) :: map()
    @spec batch_modify_messages_body(map()) :: map()
    @spec create_draft_body(map()) :: map()
    @spec draft_list_params(map()) :: keyword()
    @spec history_list_params(map()) :: keyword()
    @spec label_body(map()) :: map()
    @spec message_list_params(map()) :: keyword()
    @spec metadata_get_params(map()) :: keyword()
    @spec modify_labels_body(map()) :: map()
    @spec send_draft_body(map()) :: map()
    @spec send_message_body(map()) :: map()
    @spec thread_list_params(map()) :: keyword()
    @spec update_draft_body(map()) :: map()
    @spec watch_body(map()) :: map()
  end

  public_api Jido.Connect.Gmail.Client.Response do
    @spec handle_attachment_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_draft_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_draft_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_empty_response(term(), map()) :: {:error, term()} | {:ok, map()}
    @spec handle_history_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_label_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_label_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_message_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_message_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_profile_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_stop_watch_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_thread_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_thread_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_watch_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Gmail.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec base_url() :: String.t()
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Gmail.Client.Users do
    @spec apply_message_labels(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec batch_delete_messages(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec batch_modify_messages(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_draft(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_label(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_draft(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_label(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_thread(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_attachment(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_draft(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_label(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_profile(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_thread(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_drafts(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_history(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_labels(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_messages(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_threads(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec modify_thread(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec send_draft(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec send_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec start_watch(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec stop_watch(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec trash_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec trash_thread(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec untrash_message(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec untrash_thread(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_draft(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec update_label(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Gmail.Client do
    @function apply_message_labels: 2
    @function batch_delete_messages: 2
    @function batch_modify_messages: 2
    @function create_draft: 2
    @function create_label: 2
    @function delete_draft: 2
    @function delete_label: 2
    @function delete_message: 2
    @function delete_thread: 2
    @function get_attachment: 2
    @function get_attachment_content: 2
    @function get_draft: 2
    @function get_label: 2
    @function get_message: 2
    @function get_message_content: 2
    @function get_profile: 2
    @function get_thread: 2
    @function get_thread_content: 2
    @function list_drafts: 2
    @function list_history: 2
    @function list_labels: 2
    @function list_messages: 2
    @function list_threads: 2
    @function modify_thread: 2
    @function send_draft: 2
    @function send_message: 2
    @function start_watch: 2
    @function stop_watch: 2
    @function trash_message: 2
    @function trash_thread: 2
    @function untrash_message: 2
    @function untrash_thread: 2
    @function update_draft: 2
    @function update_label: 2
  end

  public_api Jido.Connect.Gmail.Draft do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct draft_id: :required, message: :optional, metadata: :optional
    @type t() :: %Jido.Connect.Gmail.Draft{
            draft_id: binary(),
            message:
              %Jido.Connect.Gmail.Message{
                headers: [map()],
                history_id: binary() | nil | nil,
                internal_date: binary() | nil | nil,
                label_ids: [binary()],
                message_id: binary(),
                metadata: map(),
                payload_summary: map(),
                size_estimate: integer() | nil | nil,
                snippet: binary() | nil | nil,
                thread_id: binary() | nil | nil
              }
              | nil
              | nil,
            metadata: map()
          }
  end

  public_api Jido.Connect.Gmail.Label do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct color: :optional,
            label_id: :required,
            label_list_visibility: :optional,
            message_list_visibility: :optional,
            messages_total: :optional,
            messages_unread: :optional,
            metadata: :optional,
            name: :required,
            threads_total: :optional,
            threads_unread: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Gmail.Label{
            color: map(),
            label_id: binary(),
            label_list_visibility: binary() | nil | nil,
            message_list_visibility: binary() | nil | nil,
            messages_total: integer() | nil | nil,
            messages_unread: integer() | nil | nil,
            metadata: map(),
            name: binary(),
            threads_total: integer() | nil | nil,
            threads_unread: integer() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Gmail.MIME.Charset do
    @spec canonical(String.t()) :: String.t()
    @spec decode(binary(), String.t()) :: :error | {:ok, String.t()}
  end

  public_api Jido.Connect.Gmail.MIME.Traversal do
    @function attachment: 2
    @function traverse: 1
    @spec attachment(term(), String.t(), keyword()) ::
            {:error, Jido.Connect.Error.error()}
            | {:ok, manifest_entry(), {:external, String.t()} | {:inline, String.t()}}
    @spec decode_external_text_part(map(), String.t()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, text_part()}
    @spec traverse(term(), keyword()) :: {:error, Jido.Connect.Error.error()} | {:ok, t()}
    @spec verify_attachment_data(manifest_entry(), String.t()) ::
            :ok | {:error, Jido.Connect.Error.error()}
    @type external_text_part() :: %{
            part_id: String.t(),
            attachment_id: String.t(),
            mime_type: String.t(),
            charset: String.t(),
            size: nil | non_neg_integer()
          }
    @type manifest_entry() :: %{
            part_id: String.t(),
            attachment_id: String.t() | nil,
            filename: String.t() | nil,
            mime_type: String.t(),
            size: nil | non_neg_integer(),
            disposition: String.t() | nil,
            content_id: String.t() | nil
          }
    @type t() :: %{
            text_parts: [text_part()],
            attachments: [manifest_entry()],
            external_text_parts: [external_text_part()],
            messages: [map()]
          }
    @type text_part() :: %{
            part_id: String.t(),
            mime_type: String.t(),
            charset: String.t(),
            size: non_neg_integer(),
            content: String.t() | nil,
            content_base64: String.t() | nil,
            encoding: String.t(),
            decoded: boolean()
          }
  end

  public_api Jido.Connect.Gmail.MIME do
    @spec build_raw(map()) :: {:error, term()} | {:ok, String.t()}
  end

  public_api Jido.Connect.Gmail.Message do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct headers: :optional,
            history_id: :optional,
            internal_date: :optional,
            label_ids: :optional,
            message_id: :required,
            metadata: :optional,
            payload_summary: :optional,
            size_estimate: :optional,
            snippet: :optional,
            thread_id: :optional
    @type t() :: %Jido.Connect.Gmail.Message{
            headers: [map()],
            history_id: binary() | nil | nil,
            internal_date: binary() | nil | nil,
            label_ids: [binary()],
            message_id: binary(),
            metadata: map(),
            payload_summary: map(),
            size_estimate: integer() | nil | nil,
            snippet: binary() | nil | nil,
            thread_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Gmail.MessageContent do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct attachments: :optional,
            bcc: :optional,
            cc: :optional,
            date: :optional,
            from: :optional,
            headers: :optional,
            history_id: :optional,
            in_reply_to: :optional,
            internal_date: :optional,
            label_ids: :optional,
            message_id: :required,
            messages: :optional,
            metadata: :optional,
            references: :optional,
            reply_to: :optional,
            rfc_message_id: :optional,
            subject: :optional,
            text_parts: :optional,
            thread_id: :optional,
            to: :optional
    @type t() :: %Jido.Connect.Gmail.MessageContent{
            attachments: [map()],
            bcc: binary() | nil | nil,
            cc: binary() | nil | nil,
            date: binary() | nil | nil,
            from: binary() | nil | nil,
            headers: [map()],
            history_id: binary() | nil | nil,
            in_reply_to: binary() | nil | nil,
            internal_date: binary() | nil | nil,
            label_ids: [binary()],
            message_id: binary(),
            messages: [map()],
            metadata: map(),
            references: binary() | nil | nil,
            reply_to: binary() | nil | nil,
            rfc_message_id: binary() | nil | nil,
            subject: binary() | nil | nil,
            text_parts: [map()],
            thread_id: binary() | nil | nil,
            to: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Gmail.Normalizer do
    @function normalize_headers: 1
    @function reject_raw_body_keys: 1
    @function summarize_payload: 1
    @spec attachment(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Attachment.t()}
    @spec draft(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Draft.t()}
    @spec label(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Label.t()}
    @spec message(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Message.t()}
    @spec profile(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Profile.t()}
    @spec thread(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Thread.t()}
    @spec watch(map()) :: {:error, term()} | {:ok, Jido.Connect.Gmail.Watch.t()}
  end

  public_api Jido.Connect.Gmail.Privacy do
    @spec message_content_fields() :: [atom()]
    @spec raw_body_key?(term()) :: boolean()
  end

  public_api Jido.Connect.Gmail.Profile do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct email_address: :required,
            history_id: :optional,
            messages_total: :optional,
            metadata: :optional,
            threads_total: :optional
    @type t() :: %Jido.Connect.Gmail.Profile{
            email_address: binary(),
            history_id: binary() | nil | nil,
            messages_total: integer() | nil | nil,
            metadata: map(),
            threads_total: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Gmail.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Gmail.Thread do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct history_id: :optional,
            messages: :optional,
            metadata: :optional,
            snippet: :optional,
            thread_id: :required
    @type t() :: %Jido.Connect.Gmail.Thread{
            history_id: binary() | nil | nil,
            messages: [
              %Jido.Connect.Gmail.Message{
                headers: [map()],
                history_id: binary() | nil | nil,
                internal_date: binary() | nil | nil,
                label_ids: [binary()],
                message_id: binary(),
                metadata: map(),
                payload_summary: map(),
                size_estimate: integer() | nil | nil,
                snippet: binary() | nil | nil,
                thread_id: binary() | nil | nil
              }
            ],
            metadata: map(),
            snippet: binary() | nil | nil,
            thread_id: binary()
          }
  end

  public_api Jido.Connect.Gmail.ThreadContent do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct history_id: :optional, messages: :optional, metadata: :optional, thread_id: :required
    @type t() :: %Jido.Connect.Gmail.ThreadContent{
            history_id: binary() | nil | nil,
            messages: [
              %Jido.Connect.Gmail.MessageContent{
                attachments: [map()],
                bcc: binary() | nil | nil,
                cc: binary() | nil | nil,
                date: binary() | nil | nil,
                from: binary() | nil | nil,
                headers: [map()],
                history_id: binary() | nil | nil,
                in_reply_to: binary() | nil | nil,
                internal_date: binary() | nil | nil,
                label_ids: [binary()],
                message_id: binary(),
                messages: [map()],
                metadata: map(),
                references: binary() | nil | nil,
                reply_to: binary() | nil | nil,
                rfc_message_id: binary() | nil | nil,
                subject: binary() | nil | nil,
                text_parts: [map()],
                thread_id: binary() | nil | nil,
                to: binary() | nil | nil
              }
            ],
            metadata: map(),
            thread_id: binary()
          }
  end

  public_api Jido.Connect.Gmail.Watch do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct expiration: :optional, history_id: :required, metadata: :optional
    @type t() :: %Jido.Connect.Gmail.Watch{
            expiration: binary() | nil | nil,
            history_id: binary(),
            metadata: map()
          }
  end

  public_api Jido.Connect.Gmail.Webhook do
    @spec normalize_pubsub_push(map()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
  end

  public_api Jido.Connect.Gmail do
    @function content_pack: 0
    @function destructive_pack: 0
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
