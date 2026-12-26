defmodule JidoConnectGoogleForms.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Forms.BatchUpdateRequest do
    @function max_requests: 0
    @function supported_operations: 0
    @function validate_requests: 1
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct form_id: :required, metadata: :optional, requests: :required, write_control: :optional
    @type t() :: %Jido.Connect.Google.Forms.BatchUpdateRequest{
            form_id: binary(),
            metadata: map(),
            requests: [map()],
            write_control: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.BatchUpdateResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct form_id: :optional, metadata: :optional, replies: :optional, write_control: :optional
    @type t() :: %Jido.Connect.Google.Forms.BatchUpdateResult{
            form_id: binary() | nil | nil,
            metadata: map(),
            replies: [map()],
            write_control: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
    @spec responder() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Forms.Client.Forms do
    @spec batch_update(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec create_form(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_form(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Forms.Client.Response do
    @spec handle_batch_update_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_form_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_response_get_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_response_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_watch_delete_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_watch_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Forms.Client.Responses do
    @spec get_response(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_responses(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Forms.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec forms_base_url() :: String.t()
    @spec forms_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Forms.Client.Watches do
    @spec create_watch(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec delete_watch(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec event_types() :: [String.t()]
    @spec renew_watch(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Forms.Client do
    @function batch_update: 2
    @function create_form: 2
    @function create_watch: 2
    @function delete_watch: 2
    @function get_form: 2
    @function get_response: 2
    @function list_responses: 2
    @function renew_watch: 2
  end

  public_api Jido.Connect.Google.Forms.Form do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            editor_file_url: :optional,
            form_id: :required,
            form_url: :optional,
            items: :optional,
            linked_sheet_id: :optional,
            metadata: :optional,
            published: :optional,
            revision_id: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Google.Forms.Form{
            description: binary() | nil | nil,
            editor_file_url: binary() | nil | nil,
            form_id: binary(),
            form_url: binary() | nil | nil,
            items: [
              %Jido.Connect.Google.Forms.QuestionItem{
                description: binary() | nil | nil,
                image: map() | nil | nil,
                item_id: binary() | nil | nil,
                metadata: map(),
                question_details: map() | nil | nil,
                question_id: binary() | nil | nil,
                question_type: binary() | nil | nil,
                required: boolean() | nil | nil,
                title: binary() | nil | nil,
                video: map() | nil | nil
              }
            ],
            linked_sheet_id: binary() | nil | nil,
            metadata: map(),
            published: boolean() | nil | nil,
            revision_id: binary() | nil | nil,
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.Normalizer do
    @spec batch_update_result(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Forms.BatchUpdateResult.t()}
    @spec form(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Forms.Form.t()}
    @spec question_item(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Forms.QuestionItem.t()}
    @spec response(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Forms.Response.t()}
    @spec watch(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Forms.Watch.t()}
  end

  public_api Jido.Connect.Google.Forms.QuestionItem do
    @function known_question_types: 0
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            image: :optional,
            item_id: :optional,
            metadata: :optional,
            question_details: :optional,
            question_id: :optional,
            question_type: :optional,
            required: :optional,
            title: :optional,
            video: :optional
    @type t() :: %Jido.Connect.Google.Forms.QuestionItem{
            description: binary() | nil | nil,
            image: map() | nil | nil,
            item_id: binary() | nil | nil,
            metadata: map(),
            question_details: map() | nil | nil,
            question_id: binary() | nil | nil,
            question_type: binary() | nil | nil,
            required: boolean() | nil | nil,
            title: binary() | nil | nil,
            video: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.Response do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct answers: :optional,
            create_time: :optional,
            form_id: :optional,
            last_submitted_time: :optional,
            metadata: :optional,
            respondent_email: :optional,
            response_id: :optional,
            total_score: :optional
    @type t() :: %Jido.Connect.Google.Forms.Response{
            answers: [map()],
            create_time: binary() | nil | nil,
            form_id: binary() | nil | nil,
            last_submitted_time: binary() | nil | nil,
            metadata: map(),
            respondent_email: binary() | nil | nil,
            response_id: binary() | nil | nil,
            total_score: float() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Forms.Watch do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct create_time: :optional,
            error_type: :optional,
            event_type: :optional,
            expire_time: :optional,
            metadata: :optional,
            state: :optional,
            target_id: :optional,
            watch_id: :optional
    @type t() :: %Jido.Connect.Google.Forms.Watch{
            create_time: binary() | nil | nil,
            error_type: binary() | nil | nil,
            event_type: binary() | nil | nil,
            expire_time: binary() | nil | nil,
            metadata: map(),
            state: binary() | nil | nil,
            target_id: binary() | nil | nil,
            watch_id: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Forms.Webhook do
    @spec normalize_pubsub_push(map()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
    @spec normalize_signal(Jido.Connect.WebhookDelivery.t() | map()) ::
            {:error, Jido.Connect.Error.ProviderError.t()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Forms do
    @function editor_pack: 0
    @function readonly_pack: 0
    @function responder_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
