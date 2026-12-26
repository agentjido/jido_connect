defmodule JidoConnectTrello.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Trello.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec destructive() :: Jido.Connect.Catalog.Pack.t()
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec reader() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Trello.OAuth do
    @spec begin(keyword()) :: {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec exchange_code(String.t(), map(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
    @spec refresh_token(String.t(), map(), keyword()) ::
            {:error, Jido.Connect.Error.error()} | {:ok, map()}
  end

  public_api Jido.Connect.Trello do
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
