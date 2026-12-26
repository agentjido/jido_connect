defmodule JidoConnectGoogleContacts.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Contacts.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec manager() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Contacts.Client.ContactGroups do
    @function batch_get_contact_groups: 2
    @function create_contact_group: 2
    @function delete_contact_group: 2
    @function get_contact_group: 2
    @function list_contact_groups: 2
    @function modify_contact_group_members: 2
    @function update_contact_group: 2
  end

  public_api Jido.Connect.Google.Contacts.Client.OtherContacts do
    @function copy_other_contact: 2
    @function list_other_contacts: 2
    @function search_other_contacts: 2
  end

  public_api Jido.Connect.Google.Contacts.Client.Params do
    @function batch_create_contacts_body: 1
    @function batch_delete_contacts_body: 1
    @function batch_get_contact_groups_params: 1
    @function batch_get_people_params: 1
    @function batch_update_contacts_body: 1
    @function contact_body: 1
    @function contact_group_body: 1
    @function copy_other_contact_body: 1
    @function create_contact_group_params: 1
    @function create_contact_params: 1
    @function default_directory_sources: 0
    @function default_group_fields: 0
    @function default_other_contact_copy_fields: 0
    @function default_other_contact_fields: 0
    @function default_other_contact_search_fields: 0
    @function default_person_fields: 0
    @function default_update_person_fields: 0
    @function delete_contact_group_params: 1
    @function get_contact_group_params: 1
    @function get_person_params: 1
    @function list_contact_groups_params: 1
    @function list_directory_people_params: 1
    @function list_other_contacts_params: 1
    @function list_people_params: 1
    @function modify_contact_group_members_body: 1
    @function search_directory_people_params: 1
    @function search_other_contacts_params: 1
    @function search_people_params: 1
    @function update_contact_group_params: 1
    @function update_contact_params: 1
  end

  public_api Jido.Connect.Google.Contacts.Client.People do
    @function batch_create_contacts: 2
    @function batch_delete_contacts: 2
    @function batch_get_people: 2
    @function batch_update_contacts: 2
    @function create_contact: 2
    @function delete_contact: 2
    @function get_person: 2
    @function list_directory_people: 2
    @function list_people: 2
    @function search_directory_people: 2
    @function search_people: 2
    @function update_contact: 2
  end

  public_api Jido.Connect.Google.Contacts.Client.Response do
    @function handle_contact_delete_response: 2
    @function handle_contact_group_batch_get_response: 1
    @function handle_contact_group_delete_response: 2
    @function handle_contact_group_list_response: 1
    @function handle_contact_group_members_modify_response: 2
    @function handle_contact_group_response: 1
    @function handle_directory_people_list_response: 1
    @function handle_directory_people_search_response: 1
    @function handle_other_contacts_list_response: 1
    @function handle_person_batch_create_response: 1
    @function handle_person_batch_delete_response: 2
    @function handle_person_batch_get_response: 1
    @function handle_person_batch_update_response: 1
    @function handle_person_list_response: 1
    @function handle_person_response: 1
    @function handle_person_search_response: 1
  end

  public_api Jido.Connect.Google.Contacts.Client.Transport do
    @function base_url: 0
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @function request: 1
  end

  public_api Jido.Connect.Google.Contacts.Client do
    @function batch_create_contacts: 2
    @function batch_delete_contacts: 2
    @function batch_get_contact_groups: 2
    @function batch_get_people: 2
    @function batch_update_contacts: 2
    @function copy_other_contact: 2
    @function create_contact: 2
    @function create_contact_group: 2
    @function delete_contact: 2
    @function delete_contact_group: 2
    @function get_contact_group: 2
    @function get_person: 2
    @function list_contact_groups: 2
    @function list_directory_people: 2
    @function list_other_contacts: 2
    @function list_people: 2
    @function modify_contact_group_members: 2
    @function search_directory_people: 2
    @function search_other_contacts: 2
    @function search_people: 2
    @function update_contact: 2
    @function update_contact_group: 2
  end

  public_api Jido.Connect.Google.Contacts.Email do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct display_name: :optional,
            formatted_type: :optional,
            metadata: :optional,
            primary?: :optional,
            type: :optional,
            value: :required
    @type t() :: %Jido.Connect.Google.Contacts.Email{
            display_name: binary() | nil | nil,
            formatted_type: binary() | nil | nil,
            metadata: map(),
            primary?: boolean(),
            type: binary() | nil | nil,
            value: binary()
          }
  end

  public_api Jido.Connect.Google.Contacts.Group do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct client_data: :optional,
            etag: :optional,
            formatted_name: :optional,
            group_id: :optional,
            group_type: :optional,
            member_count: :optional,
            member_resource_names: :optional,
            metadata: :optional,
            name: :optional,
            resource_name: :required
    @type t() :: %Jido.Connect.Google.Contacts.Group{
            client_data: [map()],
            etag: binary() | nil | nil,
            formatted_name: binary() | nil | nil,
            group_id: binary() | nil | nil,
            group_type: binary() | nil | nil,
            member_count: integer() | nil | nil,
            member_resource_names: [binary()],
            metadata: map(),
            name: binary() | nil | nil,
            resource_name: binary()
          }
  end

  public_api Jido.Connect.Google.Contacts.Normalizer do
    @function email: 1
    @function group: 1
    @function organization: 1
    @function person: 1
    @function phone: 1
  end

  public_api Jido.Connect.Google.Contacts.Organization do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct current?: :optional,
            department: :optional,
            domain: :optional,
            end_date: :optional,
            formatted_type: :optional,
            metadata: :optional,
            name: :optional,
            primary?: :optional,
            start_date: :optional,
            symbol: :optional,
            title: :optional,
            type: :optional
    @type t() :: %Jido.Connect.Google.Contacts.Organization{
            current?: boolean(),
            department: binary() | nil | nil,
            domain: binary() | nil | nil,
            end_date: map() | nil | nil,
            formatted_type: binary() | nil | nil,
            metadata: map(),
            name: binary() | nil | nil,
            primary?: boolean(),
            start_date: map() | nil | nil,
            symbol: binary() | nil | nil,
            title: binary() | nil | nil,
            type: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Contacts.Person do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct addresses: :optional,
            birthdays: :optional,
            display_name: :optional,
            email_addresses: :optional,
            etag: :optional,
            family_name: :optional,
            given_name: :optional,
            memberships: :optional,
            metadata: :optional,
            names: :optional,
            organizations: :optional,
            person_id: :optional,
            phone_numbers: :optional,
            photos: :optional,
            resource_name: :required,
            urls: :optional
    @type t() :: %Jido.Connect.Google.Contacts.Person{
            addresses: [map()],
            birthdays: [map()],
            display_name: binary() | nil | nil,
            email_addresses: [
              %Jido.Connect.Google.Contacts.Email{
                display_name: binary() | nil | nil,
                formatted_type: binary() | nil | nil,
                metadata: map(),
                primary?: boolean(),
                type: binary() | nil | nil,
                value: binary()
              }
            ],
            etag: binary() | nil | nil,
            family_name: binary() | nil | nil,
            given_name: binary() | nil | nil,
            memberships: [map()],
            metadata: map(),
            names: [map()],
            organizations: [
              %Jido.Connect.Google.Contacts.Organization{
                current?: boolean(),
                department: binary() | nil | nil,
                domain: binary() | nil | nil,
                end_date: map() | nil | nil,
                formatted_type: binary() | nil | nil,
                metadata: map(),
                name: binary() | nil | nil,
                primary?: boolean(),
                start_date: map() | nil | nil,
                symbol: binary() | nil | nil,
                title: binary() | nil | nil,
                type: binary() | nil | nil
              }
            ],
            person_id: binary() | nil | nil,
            phone_numbers: [
              %Jido.Connect.Google.Contacts.Phone{
                canonical_form: binary() | nil | nil,
                formatted_type: binary() | nil | nil,
                metadata: map(),
                primary?: boolean(),
                type: binary() | nil | nil,
                value: binary()
              }
            ],
            photos: [map()],
            resource_name: binary(),
            urls: [map()]
          }
  end

  public_api Jido.Connect.Google.Contacts.Phone do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct canonical_form: :optional,
            formatted_type: :optional,
            metadata: :optional,
            primary?: :optional,
            type: :optional,
            value: :required
    @type t() :: %Jido.Connect.Google.Contacts.Phone{
            canonical_form: binary() | nil | nil,
            formatted_type: binary() | nil | nil,
            metadata: map(),
            primary?: boolean(),
            type: binary() | nil | nil,
            value: binary()
          }
  end

  public_api Jido.Connect.Google.Contacts.ScopeResolver do
    @function required_scopes: 3
  end

  public_api Jido.Connect.Google.Contacts do
    @function destructive_pack: 0
    @function manager_pack: 0
    @function readonly_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
