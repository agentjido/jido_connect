defmodule Jido.Connect.PostHog.Client do
  @moduledoc """
  PostHog REST client boundary.

  New code should prefer the API-area modules under `Jido.Connect.PostHog.Client.*`
  for a narrower dependency surface.
  """

  alias Jido.Connect.PostHog.Client.Transport

  @doc "Lists events for a project."
  def list_events(api_key, opts \\ [])
      when is_binary(api_key) and is_list(opts) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    params =
      []
      |> maybe_put_param(:limit, Keyword.get(opts, :limit))
      |> maybe_put_param(:offset, Keyword.get(opts, :offset))
      |> maybe_put_param(:event, Keyword.get(opts, :event))
      |> maybe_put_param(:distinct_id, Keyword.get(opts, :distinct_id))

    Req.get(request, url: project_path(opts, "/events/"), params: clean_params(params))
  end

  @doc "Fetches a single event by its UUID."
  def get_event(event_id, api_key, opts \\ [])
      when is_binary(event_id) and is_binary(api_key) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    Req.get(request,
      url: project_path(opts, "/events/#{event_id}/"),
      params: []
    )
  end

  @doc "Lists persons for a project."
  def list_persons(api_key, opts \\ [])
      when is_binary(api_key) and is_list(opts) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    params =
      []
      |> maybe_put_param(:limit, Keyword.get(opts, :limit))
      |> maybe_put_param(:offset, Keyword.get(opts, :offset))
      |> maybe_put_param(:search, Keyword.get(opts, :search))

    Req.get(request, url: project_path(opts, "/persons/"), params: clean_params(params))
  end

  @doc "Fetches a single person by their distinct ID."
  def get_person(distinct_id, api_key, opts \\ [])
      when is_binary(distinct_id) and is_binary(api_key) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    Req.get(request,
      url: project_path(opts, "/persons/"),
      params: [distinct_id: distinct_id]
    )
  end

  # ---------------------------------------------------------------------------
  # Insights
  # ---------------------------------------------------------------------------

  @doc "Lists insights for a project."
  def list_insights(api_key, opts \\ [])
      when is_binary(api_key) and is_list(opts) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    params =
      []
      |> maybe_put_param(:limit, Keyword.get(opts, :limit))
      |> maybe_put_param(:offset, Keyword.get(opts, :offset))
      |> maybe_put_param(:date_from, Keyword.get(opts, :date_from))
      |> maybe_put_param(:date_to, Keyword.get(opts, :date_to))

    Req.get(request, url: project_path(opts, "/insights/"), params: clean_params(params))
  end

  @doc "Fetches a single insight by its short ID."
  def get_insight(insight_id, api_key, opts \\ [])
      when is_binary(insight_id) and is_binary(api_key) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    params =
      []
      |> maybe_put_param(:date_from, Keyword.get(opts, :date_from))
      |> maybe_put_param(:date_to, Keyword.get(opts, :date_to))

    Req.get(request,
      url: project_path(opts, "/insights/#{insight_id}/"),
      params: clean_params(params)
    )
  end

  # ---------------------------------------------------------------------------
  # HogQL query
  # ---------------------------------------------------------------------------

  @doc "Executes a HogQL query against a PostHog project."
  def run_query(api_key, query, opts \\ [])
      when is_binary(api_key) and is_binary(query) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    body =
      %{"query" => %{"kind" => "HogQLQuery", "query" => query}}
      |> maybe_put_body_param(:date_from, Keyword.get(opts, :date_from))
      |> maybe_put_body_param(:date_to, Keyword.get(opts, :date_to))

    Req.post(request,
      url: project_path(opts, "/query/"),
      json: body
    )
  end

  # ---------------------------------------------------------------------------
  # Event capture
  # ---------------------------------------------------------------------------

  @doc "Captures a single event via the PostHog /e/ endpoint."
  def capture_event(api_key, event, distinct_id, opts \\ [])
      when is_binary(api_key) and is_binary(event) and is_binary(distinct_id) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))
    base_url = Keyword.get(opts, :base_url, Transport.base_url())

    # The capture endpoint is on the root, not under /api/projects/
    body = %{
      api_key: api_key,
      event: event,
      distinct_id: distinct_id,
      properties: Keyword.get(opts, :properties, %{}),
      timestamp: Keyword.get(opts, :timestamp)
    }

    Req.post(request,
      url: "#{base_url}/e/",
      json: clean_body(body)
    )
  end

  @doc "Captures a batch of events via the PostHog /e/ endpoint."
  def batch_capture_events(api_key, events, opts \\ [])
      when is_binary(api_key) and is_list(events) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))
    base_url = Keyword.get(opts, :base_url, Transport.base_url())

    body = %{
      api_key: api_key,
      batch: events
    }

    Req.post(request,
      url: "#{base_url}/e/",
      json: body
    )
  end

  # ---------------------------------------------------------------------------
  # Feature flags
  # ---------------------------------------------------------------------------

  @doc "Evaluates a feature flag for a given distinct ID via the /decide/ endpoint."
  def decide_feature_flag(flag_key, distinct_id, api_key, opts \\ [])
      when is_binary(flag_key) and is_binary(distinct_id) and is_binary(api_key) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))
    base_url = Keyword.get(opts, :base_url, Transport.base_url())

    body = %{
      token: api_key,
      distinct_id: distinct_id,
      groups: Keyword.get(opts, :groups, %{}),
      person_properties: Keyword.get(opts, :person_properties, %{})
    }

    Req.post(request,
      url: "#{base_url}/decide/?v=3",
      json: body
    )
  end

  @doc "Lists feature flags for a project."
  def list_feature_flags(api_key, opts \\ [])
      when is_binary(api_key) and is_list(opts) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    params =
      []
      |> maybe_put_param(:limit, Keyword.get(opts, :limit))
      |> maybe_put_param(:offset, Keyword.get(opts, :offset))

    Req.get(request,
      url: project_path(opts, "/feature_flags/"),
      params: clean_params(params)
    )
  end

  @doc "Fetches a single feature flag by its ID."
  def get_feature_flag(flag_id, api_key, opts \\ [])
      when is_binary(flag_id) and is_binary(api_key) do
    request = Transport.request(api_key, Keyword.take(opts, [:base_url, :req_options]))

    Req.get(request,
      url: project_path(opts, "/feature_flags/#{flag_id}/"),
      params: []
    )
  end

  @doc "Returns the configured or injected client module."
  def resolve(%{posthog_client: client}) when is_atom(client), do: client
  def resolve(_credentials), do: __MODULE__

  @doc "Extracts the bearer token from credential fields."
  def credential_token(credentials) do
    Map.get(credentials, :access_token) || Map.get(credentials, :api_key)
  end

  @doc """
  Returns request options derived from credential lease fields.

  OAuth leases carry the regional (or self-hosted) API `:base_url`; any lease
  may carry a `:project_id` for project-scoped endpoints.
  """
  def credential_opts(credentials) when is_map(credentials) do
    for key <- [:base_url, :project_id],
        value = Map.get(credentials, key),
        value not in [nil, ""] do
      {key, value}
    end
  end

  @doc """
  Calls `client.fun(args...)`, appending credential lease options only when
  there are some, so injected clients without a trailing `opts` argument keep
  working for API-key credentials.
  """
  def call(client, fun, args, credentials) when is_atom(client) and is_list(args) do
    case credential_opts(credentials) do
      [] -> apply(client, fun, args)
      opts -> apply(client, fun, args ++ [opts])
    end
  end

  @doc """
  Builds a project-scoped API path.

  Uses `opts[:project_id]` (usually from the credential lease). Without one,
  the path keeps Req's `:project_id` placeholder so a host-configured
  `path_params: [project_id: ...]` in `req_options` still selects the project.
  PostHog's `@current` alias is never used: it follows the project the user
  last opened and is removed for user-scoped requests on 2027-04-30.
  """
  def project_path(opts, suffix) when is_list(opts) and is_binary(suffix) do
    case Keyword.get(opts, :project_id) do
      nil -> "/api/projects/:project_id" <> suffix
      project_id -> "/api/projects/" <> URI.encode_www_form(to_string(project_id)) <> suffix
    end
  end

  defp maybe_put_param(params, _key, nil), do: params
  defp maybe_put_param(params, key, value), do: [{key, value} | params]

  defp maybe_put_body_param(body, _key, nil), do: body
  defp maybe_put_body_param(body, key, value), do: Map.put(body, key, value)

  defp clean_params(params), do: Enum.reverse(params)

  defp clean_body(body) do
    body
    |> Enum.reject(fn {_k, v} -> is_nil(v) end)
    |> Map.new()
  end
end
