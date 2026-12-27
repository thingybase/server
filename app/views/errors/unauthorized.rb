# frozen_string_literal: true

class Views::Errors::Unauthorized < Views::Focused
  # Rendered as an image for link previews.
  class Preview < Views::Base
    def view_template
      render Views::Layouts::Base.new do
        div(class: "min-h-screen flex flex-col items-center justify-center gap-8 p-16") do
          render Components::Icon.new("key", class: "w-48")
          h1(class: "text-6xl font-bold text-center") { "Log in to view this protected content" }
        end
      end
    end
  end

  def title = "This content is protected"
  def subtitle = "Log in to access this content"
  def icon = "key"

  def view_template
    a(href: new_session_path, class: "btn btn-primary self-start") { "Log in →" }
  end
end
