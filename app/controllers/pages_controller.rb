# Serves the content in `app/content/pages`. Each page's `layout` is a view in `Views::Pages`.
class PagesController < Sitepress::SiteController
  DEFAULT_LAYOUT = "page"

  skip_security!
  layout false

  # The native apps are for somebody's things. Opening one lands in their account or on
  # signing in, never on the homepage, and a content page opens in a browser over the app.
  before_action if: -> { shell_app? } do
    request.path == "/" ? redirect_to(launch_url) : shell_present(:external)
  end

  protected
    def render_resource_with_handler(resource)
      body = render_to_string(resource, layout: false)
      layout = Views::Pages.const_get(resource.data.fetch("layout", DEFAULT_LAYOUT).camelize)
      render layout.new(resource, body:), layout: false
    end
end
