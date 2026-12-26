defmodule Jido.Connect.GitHub.Client.Actions do
  @moduledoc "GitHub Actions workflow API boundary."

  alias Jido.Connect.GitHub.Client.{Params, Response, Transport}

  @doc "Lists runs for one workflow or the entire repository."
  @spec list_workflow_runs(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_workflow_runs(%{repo: repo} = params, access_token)
      when is_binary(repo) and is_binary(access_token) do
    {url, request_params} = Params.workflow_run_list_request(repo, params)

    access_token
    |> Transport.request()
    |> Req.get(url: url, params: request_params)
    |> Response.handle_workflow_run_list_response()
  end

  @doc "Lists jobs and their combined CI status for a workflow run."
  @spec list_workflow_run_jobs(map(), String.t()) :: {:ok, map()} | {:error, term()}
  def list_workflow_run_jobs(%{repo: repo, run_id: run_id} = params, access_token)
      when is_binary(repo) and is_integer(run_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.get(
      url: "/repos/#{repo}/actions/runs/#{run_id}/jobs",
      params: Params.workflow_run_job_list_params(params)
    )
    |> Response.handle_workflow_run_job_list_response()
  end

  @doc "Requests a rerun of the workflow or only the jobs that failed."
  @spec rerun_workflow_run(String.t(), integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def rerun_workflow_run(repo, run_id, opts, access_token)
      when is_binary(repo) and is_integer(run_id) and is_map(opts) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: Params.workflow_run_rerun_url(repo, run_id, opts))
    |> Response.handle_workflow_run_rerun_response()
  end

  @doc "Requests cancellation of the selected workflow run."
  @spec cancel_workflow_run(String.t(), integer(), String.t()) :: {:ok, map()} | {:error, term()}
  def cancel_workflow_run(repo, run_id, access_token)
      when is_binary(repo) and is_integer(run_id) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/actions/runs/#{run_id}/cancel")
    |> Response.handle_workflow_run_cancel_response()
  end

  @doc "Dispatches a workflow with the supplied ref and inputs."
  @spec dispatch_workflow(String.t(), String.t() | integer(), map(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def dispatch_workflow(repo, workflow, attrs, access_token)
      when is_binary(repo) and is_binary(workflow) and is_map(attrs) and is_binary(access_token) do
    access_token
    |> Transport.request()
    |> Req.post(url: "/repos/#{repo}/actions/workflows/#{workflow}/dispatches", json: attrs)
    |> Response.handle_workflow_dispatch_response()
  end
end
