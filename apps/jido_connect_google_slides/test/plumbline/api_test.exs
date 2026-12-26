defmodule JidoConnectGoogleSlides.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Connect.Google.Slides.BatchUpdateResult do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct metadata: :optional,
            presentation_id: :optional,
            replies: :optional,
            write_control: :optional
    @type t() :: %Jido.Connect.Google.Slides.BatchUpdateResult{
            metadata: map(),
            presentation_id: binary() | nil | nil,
            replies: [map()],
            write_control: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Slides.CatalogPacks do
    @spec all() :: [Jido.Connect.Catalog.Pack.t()]
    @spec editor() :: Jido.Connect.Catalog.Pack.t()
    @spec readonly() :: Jido.Connect.Catalog.Pack.t()
  end

  public_api Jido.Connect.Google.Slides.Client.Presentations do
    @spec batch_update(map(), String.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.BatchUpdateResult.t()}
    @spec create_presentation(map(), String.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Presentation.t()}
    @spec get_page_thumbnail(map(), String.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Thumbnail.t()}
    @spec get_presentation(map(), String.t()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Presentation.t()}
  end

  public_api Jido.Connect.Google.Slides.Client.Response do
    @spec handle_batch_update_response(term()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.BatchUpdateResult.t()}
    @spec handle_presentation_response(term()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Presentation.t()}
    @spec handle_thumbnail_response(term()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Thumbnail.t()}
  end

  public_api Jido.Connect.Google.Slides.Client.Transport do
    @function handle_error_response: 1
    @function invalid_success_response: 2
    @spec slides_base_url() :: String.t()
    @spec slides_request(String.t()) :: Req.Request.t()
  end

  public_api Jido.Connect.Google.Slides.Client do
    @function batch_update: 2
    @function create_presentation: 2
    @function get_page_thumbnail: 2
    @function get_presentation: 2
  end

  public_api Jido.Connect.Google.Slides.Normalizer do
    @spec batch_update_result(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.BatchUpdateResult.t()}
    @spec page_element(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.PageElement.t()}
    @spec presentation(map()) ::
            {:error, term()} | {:ok, Jido.Connect.Google.Slides.Presentation.t()}
    @spec slide(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Slides.Slide.t()}
    @spec thumbnail(map()) :: {:error, term()} | {:ok, Jido.Connect.Google.Slides.Thumbnail.t()}
  end

  public_api Jido.Connect.Google.Slides.PageElement do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct description: :optional,
            element_type: :optional,
            metadata: :optional,
            object_id: :optional,
            size: :optional,
            title: :optional,
            transform: :optional
    @type t() :: %Jido.Connect.Google.Slides.PageElement{
            description: binary() | nil | nil,
            element_type: binary() | nil | nil,
            metadata: map(),
            object_id: binary() | nil | nil,
            size: map() | nil | nil,
            title: binary() | nil | nil,
            transform: map() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Slides.Presentation do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct locale: :optional,
            metadata: :optional,
            page_height: :optional,
            page_width: :optional,
            presentation_id: :required,
            revision_id: :optional,
            slides: :optional,
            title: :optional
    @type t() :: %Jido.Connect.Google.Slides.Presentation{
            locale: binary() | nil | nil,
            metadata: map(),
            page_height: map() | nil | nil,
            page_width: map() | nil | nil,
            presentation_id: binary(),
            revision_id: binary() | nil | nil,
            slides: [
              %Jido.Connect.Google.Slides.Slide{
                elements: [
                  %Jido.Connect.Google.Slides.PageElement{
                    description: binary() | nil | nil,
                    element_type: binary() | nil | nil,
                    metadata: map(),
                    object_id: binary() | nil | nil,
                    size: map() | nil | nil,
                    title: binary() | nil | nil,
                    transform: map() | nil | nil
                  }
                ],
                layout_object_id: binary() | nil | nil,
                master_object_id: binary() | nil | nil,
                metadata: map(),
                object_id: binary() | nil | nil,
                slide_layout: binary() | nil | nil
              }
            ],
            title: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Slides.ScopeResolver do
    @spec required_scopes(map(), map(), map() | nil) :: [String.t()]
  end

  public_api Jido.Connect.Google.Slides.Slide do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct elements: :optional,
            layout_object_id: :optional,
            master_object_id: :optional,
            metadata: :optional,
            object_id: :optional,
            slide_layout: :optional
    @type t() :: %Jido.Connect.Google.Slides.Slide{
            elements: [
              %Jido.Connect.Google.Slides.PageElement{
                description: binary() | nil | nil,
                element_type: binary() | nil | nil,
                metadata: map(),
                object_id: binary() | nil | nil,
                size: map() | nil | nil,
                title: binary() | nil | nil,
                transform: map() | nil | nil
              }
            ],
            layout_object_id: binary() | nil | nil,
            master_object_id: binary() | nil | nil,
            metadata: map(),
            object_id: binary() | nil | nil,
            slide_layout: binary() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Slides.Thumbnail do
    @spec new!(map()) :: t()
    @spec new(map()) :: {:error, [Zoi.Error.t()]} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @struct content_url: :optional,
            height: :optional,
            metadata: :optional,
            mime_type: :optional,
            width: :optional
    @type t() :: %Jido.Connect.Google.Slides.Thumbnail{
            content_url: binary() | nil | nil,
            height: integer() | nil | nil,
            metadata: map(),
            mime_type: binary() | nil | nil,
            width: integer() | nil | nil
          }
  end

  public_api Jido.Connect.Google.Slides do
    @function editor_pack: 0
    @function readonly_pack: 0
    @spec catalog_packs() :: [Jido.Connect.Catalog.Pack.t()]
    @spec jido_action_modules() :: [module()]
    @spec jido_plugin_module() :: module()
    @spec jido_projection() :: Jido.Connect.Jido.PluginProjection.t()
    @spec jido_sensor_modules() :: [module()]
  end
end
