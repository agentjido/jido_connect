defmodule Jido.Connect.MicrosoftCalendar.Handlers.Actions.EventBody do
  @moduledoc false

  @spec create(map()) :: map()
  def create(input) do
    zone = Map.get(input, :time_zone, "UTC")

    %{
      "subject" => Map.get(input, :subject, ""),
      "start" => date_time(input[:start_date_time], zone),
      "end" => date_time(input[:end_date_time], zone)
    }
    |> put_optional("recurrence", input[:recurrence])
    |> common_fields(input)
    |> put_attendees(input[:attendees], :create)
  end

  @spec update(map()) :: map()
  def update(input) do
    zone = if is_nil(input[:time_zone]), do: "UTC", else: input[:time_zone]

    %{}
    |> put_optional("subject", input[:subject])
    |> put_time("start", input[:start_date_time], zone)
    |> put_time("end", input[:end_date_time], zone)
    |> common_fields(input)
    |> put_attendees(input[:attendees], :update)
  end

  defp common_fields(body, input) do
    body
    |> put_optional("isAllDay", input[:is_all_day])
    |> put_optional("sensitivity", input[:sensitivity])
    |> put_optional("showAs", input[:show_as])
    |> put_location(input[:location])
    |> put_content(input[:body], input[:content_type])
  end

  defp date_time(value, zone), do: %{"dateTime" => value, "timeZone" => zone}
  defp put_time(body, _, nil, _), do: body
  defp put_time(body, key, value, zone), do: Map.put(body, key, date_time(value, zone))
  defp put_optional(body, _, nil), do: body
  defp put_optional(body, key, value), do: Map.put(body, key, value)
  defp put_location(body, nil), do: body
  defp put_location(body, name), do: Map.put(body, "location", %{"displayName" => name})
  defp put_content(body, nil, _), do: body

  defp put_content(body, content, type) do
    format = if type == "html", do: "html", else: "text"
    Map.put(body, "body", %{"contentType" => format, "content" => content})
  end

  defp put_attendees(body, nil, _), do: body
  defp put_attendees(body, [], :create), do: body

  defp put_attendees(body, attendees, _),
    do: Map.put(body, "attendees", format_attendees(attendees))

  defp format_attendees(attendees) when is_list(attendees) do
    Enum.map(attendees, &format_attendee/1)
  end

  defp format_attendees(_), do: []

  defp format_attendee(address) when is_binary(address) do
    %{
      "emailAddress" => %{"address" => address},
      "type" => "required"
    }
  end

  defp format_attendee(%{"emailAddress" => _} = attendee), do: attendee

  defp format_attendee(%{address: address}) do
    %{"emailAddress" => %{"address" => address}, "type" => "required"}
  end
end
