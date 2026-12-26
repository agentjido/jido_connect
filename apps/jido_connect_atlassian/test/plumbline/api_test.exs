defmodule JidoConnectAtlassian.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Atlassian.ADF do
    @function from_markdown: 1
    @function project: 1
    @spec default_limits() :: [max_depth: pos_integer(), max_nodes: pos_integer()]
    @spec from_markdown(term(), max_length: pos_integer()) :: :error | {:ok, map()}
    @spec project(term(), [project_option()]) ::
            {:error, Jido.Connect.Error.ValidationError.t()} | {:ok, projection()}
    @spec to_text(term()) :: :error | {:ok, String.t()}
    @type project_option() ::
            {:max_depth, pos_integer()}
            | {:max_nodes, pos_integer()}
            | {:on_unsupported, :degrade | :fail}
    @type projection() :: %{text: String.t(), unsupported_nodes: [String.t()]}
  end
end
