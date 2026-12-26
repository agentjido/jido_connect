defmodule Jido.Connect.Bitbucket.PullRequestContractTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Bitbucket.Client.Normalizer
  alias Jido.Connect.Bitbucket.Input.PullRequests
  alias Jido.Connect.Bitbucket.PullRequestContract, as: Contract

  @repo %{workspace: "team", repository: "project"}
  @context Map.merge(@repo, %{account: "dev", page: 1, limit: 20, state: "open"})
  @page %{values: [], size: 0, page: 1, pagelen: 20}

  test "the defaults and limits agree with input validation" do
    assert {:ok, %{page: 1, limit: 20, state: "open"}} = PullRequests.validate(@repo)
    assert Contract.default_state() == "open"
    assert Contract.default_page() == 1
    assert Contract.default_limit() == 20
    assert Contract.minimum_limit() == 1
    assert Contract.maximum_limit() == 50
    assert Contract.maximum_page() == 10_000
    assert Contract.states() == ~w(open merged declined superseded)
    assert Contract.response_states() == ~w(OPEN MERGED DECLINED SUPERSEDED)
    assert Regex.match?(Regex.compile!(Contract.slug_pattern()), "repo-1")
    refute Regex.match?(Contract.slug_regex(), "nested/repo")
  end

  test "invalid filters are rejected before dispatch" do
    for input <- [nil, %{}, %{limit: 51}, %{page: 0}, %{state: "unknown"}] do
      value = if input == nil or input == %{}, do: input, else: Map.merge(@repo, input)
      assert {:error, %{reason: reason}} = PullRequests.validate(value)
      assert reason in [:invalid_bitbucket_slug, :invalid_bitbucket_input]
    end
  end

  test "a malformed item or unsafe next URL invalidates the entire page" do
    assert {:ok, %{count: 0, items: []}} = Normalizer.normalize_list(@page, @context)
    assert :error = Normalizer.normalize_list(nil, @context)
    assert :error = Normalizer.normalize_list(Map.put(@page, :next, 42), @context)

    assert :error =
             Normalizer.normalize_list(Map.put(@page, :next, "http://example.org"), @context)

    for item <- [nil, %{}, %{source: %{}, destination: %{}, links: %{}}] do
      assert :error = Normalizer.normalize_list(%{@page | size: 1, values: [item]}, @context)
    end
  end
end
