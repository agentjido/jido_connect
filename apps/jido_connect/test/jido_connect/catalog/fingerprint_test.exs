defmodule Jido.Connect.Catalog.FingerprintTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Catalog.Fingerprint

  test "canonical JSON sorts keys and encodes tuples, atoms, and non-string keys" do
    value = %{:b => 1, "a" => [1, {2, :x}], 3 => nil, :c => true}

    assert Fingerprint.canonical_json(value) == ~s({"3":null,"a":[1,[2,"x"]],"b":1,"c":true})
  end

  test "canonical JSON encodes structs as maps of their fields" do
    assert Fingerprint.canonical_json(~D[2026-01-02]) ==
             ~s({"calendar":"Elixir.Calendar.ISO","day":2,"month":1,"year":2026})
  end

  test "canonical JSON rejects keys that collide after normalization" do
    assert_raise ArgumentError, ~r/duplicate normalized map keys/, fn ->
      Fingerprint.canonical_json(%{"a" => 1, a: 2})
    end
  end

  test "fingerprints ignore key order and separate scopes" do
    first = Fingerprint.reviewed_descriptor(%{a: 1, b: {1, 2}})

    assert first == Fingerprint.reviewed_descriptor(%{b: [1, 2], a: 1})

    assert first =~
             ~r/\Ajido_connect\.catalog\.fingerprint\.v1:reviewed_descriptor:[0-9a-f]{64}\z/

    remote = Fingerprint.remote_input(%{a: 1, b: {1, 2}})

    assert remote =~ ~r/\Ajido_connect\.catalog\.fingerprint\.v1:remote_input:[0-9a-f]{64}\z/
    refute String.ends_with?(first, String.split(remote, ":") |> List.last())
  end
end
