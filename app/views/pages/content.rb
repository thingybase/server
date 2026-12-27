# frozen_string_literal: true

# A page that's part of a section, like help, with links to the rest of the section.
class Views::Pages::Content < Views::Pages::Page
  def view_template
    section(class: "container-lg") do
      title_template

      div(class: "flex flex-row gap-8") do
        div(class: "prose") do
          body_template
          p { a(href: parent.request_path) { "← Go back to #{parent.data.fetch("title")}" } } if parent
        end

        div(class: "w-24") { section_template } if parent
      end
    end
  end

  def section_template
    aside(class: "menu") do
      p(class: "menu-label") { parent.data.fetch("title") }
      ul(class: "menu-list") do
        parent.children.each do |page|
          active = page.request_path == @page.request_path
          li { a(href: page.request_path, class: ("is-active" if active), aria_current: ("page" if active)) { page.data.fetch("title") } }
        end
      end
    end
  end

  def parent = @page.parent
end
