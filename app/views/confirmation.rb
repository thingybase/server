# frozen_string_literal: true

# Focused confirmation layout: back link top-left, wordmark top-right,
# content centered on a bg-base-200 canvas. Used by sign-in and other
# single-purpose confirmation pages.
class Views::Confirmation < Components::Base
  def around_template(&)
    render Views::Layouts::Base.new(title: page_title) do
      div(class: "min-h-screen flex flex-col") do
        # The website's way back and its name. The native apps have their own bar.
        header(**Hyperkit::Attributes.header(title: page_title, class: "flex justify-between items-center px-4 py-3")) do
          a(href: cancel_url, class: "btn btn-ghost btn-sm") { "← Back" }
          logo_template
        end

        div(class: "flex-1 flex justify-center px-5 py-10 md:py-24") do
          yield
        end
      end
    end
  end

  def page_title = "Thingybase"

  def cancel_url
    raise NotImplementedError
  end

  def logo_template
    h1(class: "px-3 font-semibold") { "Thingybase" }
  end
end
