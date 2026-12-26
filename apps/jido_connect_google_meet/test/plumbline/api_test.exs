defmodule JidoConnectGoogleMeet.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Meet.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
    @spec scheduler() :: Jido.Connect.Catalog.Pack.t()
    @spec transcript_reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Meet.Client.ConferenceRecords do
    @spec get_conference_record(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_conference_records(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Params do
    @spec artifact_list_params(map()) :: map()
    @spec conference_record_list_params(map()) :: map()
    @spec fields_params(map()) :: map()
    @spec space_body(map()) :: map()
  end

  public_api Jido.Connect.Google.Meet.Client.Participants do
    @spec get_participant(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_participants(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Recordings do
    @spec get_recording(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_recordings(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Response do
    @spec handle_conference_record_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_conference_record_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_participant_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_participant_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_recording_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_recording_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_space_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_transcript_entry_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_transcript_list_response(term()) :: {:error, term()} | {:ok, map()}
    @spec handle_transcript_response(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Spaces do
    @spec create_space(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec get_space(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Transcripts do
    @spec get_transcript(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_transcript_entries(map(), String.t()) :: {:error, term()} | {:ok, map()}
    @spec list_transcripts(map(), String.t()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jido.Connect.Google.Meet.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec base_url() :: String.t()
    @spec request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Meet.Client do
    @function create_space: 2
    @function get_conference_record: 2
    @function get_participant: 2
    @function get_recording: 2
    @function get_space: 2
    @function get_transcript: 2
    @function list_conference_records: 2
    @function list_participants: 2
    @function list_recordings: 2
    @function list_transcript_entries: 2
    @function list_transcripts: 2
  end

  public_api Jido.Connect.Google.Meet.ConferenceRecord do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct conference_record_name: :required,
            end_time: :optional,
            expire_time: :optional,
            metadata: :optional,
            space: :optional,
            start_time: :optional
    @type t() :: %Jido.Connect.Google.Meet.ConferenceRecord{
            conference_record_name: binary(),
            end_time: binary() | nil | nil,
            expire_time: binary() | nil | nil,
            metadata: map(),
            space: binary() | nil | nil,
            start_time: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Meet.Normalizer do
    @spec conference_record(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Meet.ConferenceRecord.t()}
    @spec participant(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Meet.Participant.t()}
    @spec recording(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Meet.Recording.t()}
    @spec space(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Meet.Space.t()}
    @spec transcript(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Meet.Transcript.t()}
    @spec transcript_entry(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Meet.TranscriptEntry.t()}
  end

  public_api Jido.Connect.Google.Meet.Participant do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct anonymous_user: :optional,
            display_name: :optional,
            earliest_start_time: :optional,
            latest_end_time: :optional,
            metadata: :optional,
            participant_name: :required,
            phone_user: :optional,
            signed_in_user: :optional,
            user: :optional,
            user_type: :optional
    @type t() :: %Jido.Connect.Google.Meet.Participant{
            anonymous_user: map() | nil | nil,
            display_name: binary() | nil | nil,
            earliest_start_time: binary() | nil | nil,
            latest_end_time: binary() | nil | nil,
            metadata: map(),
            participant_name: binary(),
            phone_user: map() | nil | nil,
            signed_in_user: map() | nil | nil,
            user: binary() | nil | nil,
            user_type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Meet.Recording do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct drive_destination: :optional,
            drive_file_id: :optional,
            end_time: :optional,
            export_uri: :optional,
            metadata: :optional,
            recording_name: :required,
            start_time: :optional,
            state: :optional
    @type t() :: %Jido.Connect.Google.Meet.Recording{
            drive_destination: map() | nil | nil,
            drive_file_id: binary() | nil | nil,
            end_time: binary() | nil | nil,
            export_uri: binary() | nil | nil,
            metadata: map(),
            recording_name: binary(),
            start_time: binary() | nil | nil,
            state: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Meet.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Meet.Space do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct active_conference: :optional,
            config: :optional,
            gateway_sip_access: :optional,
            meeting_code: :optional,
            meeting_uri: :optional,
            metadata: :optional,
            phone_access: :optional,
            space_name: :required
    @type t() :: %Jido.Connect.Google.Meet.Space{
            active_conference: map() | nil | nil,
            config: map(),
            gateway_sip_access: [map()],
            meeting_code: binary() | nil | nil,
            meeting_uri: binary() | nil | nil,
            metadata: map(),
            phone_access: [map()],
            space_name: binary()
          }
  end

  public_api Jido.Connect.Google.Meet.Transcript do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct docs_destination: :optional,
            document_id: :optional,
            end_time: :optional,
            export_uri: :optional,
            metadata: :optional,
            start_time: :optional,
            state: :optional,
            transcript_name: :required
    @type t() :: %Jido.Connect.Google.Meet.Transcript{
            docs_destination: map() | nil | nil,
            document_id: binary() | nil | nil,
            end_time: binary() | nil | nil,
            export_uri: binary() | nil | nil,
            metadata: map(),
            start_time: binary() | nil | nil,
            state: binary() | nil | nil,
            transcript_name: binary()
          }
  end

  public_api Jido.Connect.Google.Meet.TranscriptEntry do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct end_time: :optional,
            entry_name: :required,
            language_code: :optional,
            metadata: :optional,
            participant: :optional,
            start_time: :optional,
            text: :optional
    @type t() :: %Jido.Connect.Google.Meet.TranscriptEntry{
            end_time: binary() | nil | nil,
            entry_name: binary(),
            language_code: binary() | nil | nil,
            metadata: map(),
            participant: binary() | nil | nil,
            start_time: binary() | nil | nil,
            text: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Meet do
    @function reader_pack: 0
    @function scheduler_pack: 0
    @function transcript_reader_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
