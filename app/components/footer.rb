# frozen_string_literal: true

class Components::Footer < Components::Base
  def view_template
    footer(class: "footer bg-neutral text-neutral-content flex flex-col md:flex-row gap-8 md:gap-24 p-container") do
      div(class: "flex flex-col gap-4") do
        hgroup do
          h4(class: "text-lg font-bold") { "Create an account in a few minutes" }
          h2(class: "text-md") { "You'll get everything organized in no time" }
        end
        a(href: launch_path, class: "btn is-medium is-primary", role: "button") { "Sign up →" }
      end

      div(class: "flex flex-col md:flex-row gap-8") do
        links "Learn",
          "About" => page_path("about"),
          "Projects" => page_path("projects"),
          "Help" => page_path("help"),
          "Twitter" => "https://www.twitter.com/thingybase"
        links "Trust",
          "Privacy" => page_path("trust/privacy"),
          "Terms" => page_path("trust/terms")
      end
    end
  end

  def links(title, pages)
    div(class: "flex flex-col gap-2") do
      h4(class: "font-bold") { title }
      ul do
        pages.each do |name, url|
          li { a(href: url) { name } }
        end
      end
    end
  end
end
