defmodule Jido.Connect.Zot.Client.Paths do
  @moduledoc false
  alias Jido.Connect.Error
  @component ~r/\A[a-z0-9]+(?:(?:[._]|__|-+)[a-z0-9]+)*\z/
  @tag ~r/\A[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}\z/
  @digest ~r/\Asha256:[a-f0-9]{64}\z/

  def repository(value) when is_binary(value) do
    if byte_size(value) in 1..255 and
         Enum.all?(String.split(value, "/"), &Regex.match?(@component, &1)),
       do: :ok,
       else: invalid(:repository)
  end

  def repository(_), do: invalid(:repository)

  def tag(value) when is_binary(value),
    do: if(Regex.match?(@tag, value), do: :ok, else: invalid(:tag))

  def tag(_), do: invalid(:tag)

  def digest(value) when is_binary(value),
    do: if(Regex.match?(@digest, value), do: :ok, else: invalid(:digest))

  def digest(_), do: invalid(:digest)

  def reference(value),
    do: if(tag(value) == :ok or digest(value) == :ok, do: :ok, else: invalid(:reference))

  def invalid(field),
    do: {:error, Error.validation("Invalid Zot input", reason: :invalid_input, subject: field)}
end
