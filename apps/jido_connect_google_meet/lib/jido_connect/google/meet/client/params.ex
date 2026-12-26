defmodule Jido.Connect.Google.Meet.Client.Params do
  @moduledoc "Google Meet request parameter helpers."

  alias Jido.Connect.Data

  @doc "Builds query params for Meet requests that support partial response fields."
  @spec fields_params(map()) :: map()
  def fields_params(params) do
    %{
      fields: Data.get(params, :fields)
    }
    |> Data.compact()
  end

  @doc "Builds query params for conference record list requests."
  @spec conference_record_list_params(map()) :: map()
  def conference_record_list_params(params) do
    %{
      pageSize: Data.get(params, :page_size),
      pageToken: Data.get(params, :page_token),
      filter: Data.get(params, :filter),
      fields: Data.get(params, :fields)
    }
    |> Data.compact()
  end

  @doc "Builds query params for Meet artifact list requests."
  @spec artifact_list_params(map()) :: map()
  def artifact_list_params(params) do
    %{
      pageSize: Data.get(params, :page_size),
      pageToken: Data.get(params, :page_token),
      fields: Data.get(params, :fields)
    }
    |> Data.compact()
  end

  @doc "Builds a Google Meet Space request body."
  @spec space_body(map()) :: map()
  def space_body(params) do
    %{
      config: config_body(params)
    }
    |> Data.compact()
  end

  defp config_body(params) do
    raw_config =
      case Data.get(params, :config, %{}) do
        config when is_map(config) -> config
        _other -> %{}
      end

    generated_config =
      %{
        "accessType" => Data.get(params, :access_type),
        "entryPointAccess" => Data.get(params, :entry_point_access),
        "moderation" => Data.get(params, :moderation),
        "moderationRestrictions" => Data.get(params, :moderation_restrictions),
        "attendanceReportGenerationType" => Data.get(params, :attendance_report_generation_type),
        "artifactConfig" => Data.get(params, :artifact_config)
      }
      |> Data.compact()

    raw_config
    |> Map.merge(generated_config)
    |> empty_to_nil()
  end

  defp empty_to_nil(map) when map == %{}, do: nil
  defp empty_to_nil(map), do: map
end
