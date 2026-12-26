defmodule Jido.Connect.Salesforce.Client.Params do
  @moduledoc "Salesforce REST API request parameter helpers."

  alias Jido.Connect.Data

  @default_contact_fields [
    "Id",
    "FirstName",
    "LastName",
    "Email",
    "Phone",
    "Title",
    "AccountId",
    "CreatedDate",
    "LastModifiedDate"
  ]

  @doc "Returns the default contact fields."
  @spec default_contact_fields() :: [String.t()]
  def default_contact_fields, do: @default_contact_fields

  @doc "Builds a SOQL query for contact list requests."
  @spec contacts_soql(keyword() | map()) :: String.t()
  def contacts_soql(opts \\ []) do
    opts = Map.new(opts)
    fields = Data.get(opts, :fields) || @default_contact_fields
    where = Data.get(opts, :where)
    limit = Data.get(opts, :limit)
    offset = Data.get(opts, :offset)

    field_list = Enum.join(fields, ", ")

    query = "SELECT #{field_list} FROM Contact"

    query =
      case where do
        nil -> query
        clause -> "#{query} WHERE #{clause}"
      end

    query =
      case limit do
        nil -> query
        n -> "#{query} LIMIT #{n}"
      end

    query =
      case offset do
        nil -> query
        n -> "#{query} OFFSET #{n}"
      end

    query
  end

  @doc "Builds the JSON body for contact create/update requests."
  @spec contact_write_body(map()) :: map()
  def contact_write_body(params) do
    build_properties(params, %{
      first_name: "FirstName",
      last_name: "LastName",
      email: "Email",
      phone: "Phone",
      title: "Title",
      account_id: "AccountId"
    })
  end

  @doc "Builds the JSON body for lead create/update requests."
  @spec lead_write_body(map()) :: map()
  def lead_write_body(params) do
    build_properties(params, %{
      first_name: "FirstName",
      last_name: "LastName",
      email: "Email",
      phone: "Phone",
      company: "Company",
      title: "Title",
      status: "LeadSource",
      source: "LeadSource",
      owner_id: "OwnerId"
    })
  end

  @doc "Builds the JSON body for task create/update requests."
  @spec task_write_body(map()) :: map()
  def task_write_body(params) do
    build_properties(params, %{
      subject: "Subject",
      status: "Status",
      priority: "Priority",
      description: "Description",
      who_id: "WhoId",
      what_id: "WhatId",
      owner_id: "OwnerId",
      activity_date: "ActivityDate"
    })
  end

  @doc "Builds the JSON body for a generic SObject create/update request."
  @spec record_write_body(map()) :: map()
  def record_write_body(params) do
    extra = Data.get(params, :properties, %{}) || %{}
    fields = Data.get(params, :fields, %{}) || %{}
    Map.merge(fields, extra)
  end

  defp build_properties(params, field_map) do
    extra = Data.get(params, :properties, %{}) || %{}

    mapped =
      field_map
      |> Enum.reduce(%{}, fn {param_key, api_key}, acc ->
        case Data.get(params, param_key) do
          nil -> acc
          value -> Map.put(acc, api_key, to_string(value))
        end
      end)

    Map.merge(mapped, extra)
  end
end
