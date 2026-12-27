# frozen_string_literal: true

class Views::Errors::NotFound < Views::Focused
  include Phlex::Rails::Helpers::Request

  def title = "Not found"
  def icon = "open-cardboard-box"

  def view_template
    p do
      plain "The resource #{request.url} was not found. Make sure the URL is correct or start over from the "
      a(href: root_path, class: "link") { "homepage" }
      plain "."
    end
  end
end
