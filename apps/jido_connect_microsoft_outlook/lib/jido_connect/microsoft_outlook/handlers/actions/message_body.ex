defmodule Jido.Connect.MicrosoftOutlook.Handlers.Actions.MessageBody do
  @moduledoc false

  @spec draft(map()) :: map()
  def draft(input) do
    %{}
    |> put_subject(input[:subject])
    |> put_body(input[:body], input[:content_type])
    |> put_recipients("toRecipients", input[:to])
  end

  @spec envelope(map()) :: map()
  def envelope(input) do
    message =
      draft(input)
      |> put_recipients("ccRecipients", input[:cc])
      |> put_recipients("bccRecipients", input[:bcc])
      |> put_recipients("replyTo", input[:reply_to])

    %{"message" => message}
  end

  defp put_subject(message, nil), do: message
  defp put_subject(message, subject), do: Map.put(message, "subject", subject)

  defp put_body(message, nil, _type), do: message

  defp put_body(message, content, type) do
    format = if type == "html", do: "html", else: "text"
    Map.put(message, "body", %{"contentType" => format, "content" => content})
  end

  defp put_recipients(message, _key, nil), do: message
  defp put_recipients(message, key, []) when key != "toRecipients", do: message

  defp put_recipients(message, key, recipients),
    do: Map.put(message, key, format_recipients(recipients))

  defp format_recipients(recipients) when is_list(recipients) do
    Enum.map(recipients, &format_recipient/1)
  end

  defp format_recipients(_), do: []

  defp format_recipient(address) when is_binary(address) do
    %{"emailAddress" => %{"address" => address}}
  end

  defp format_recipient(%{"emailAddress" => _} = recipient), do: recipient
  defp format_recipient(%{address: address}), do: %{"emailAddress" => %{"address" => address}}
end
