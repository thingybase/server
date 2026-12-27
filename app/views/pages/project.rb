# frozen_string_literal: true

# Something people can do with Thingybase, with a big picture.
class Views::Pages::Project < Views::Pages::Page
  register_value_helper :background_image_style

  def view_template
    div(class: "flex flex-col justify-center min-h-[75vh]", style: safe(background_image_style(url: @page.data.fetch("image_url")))) do
      div(class: "flex flex-col gap-2 align-left p-4 md:p-24") do
        h1(class: "text-5xl font-bold px-2 py-1 bg-base-100 bg-opacity-90 max-w-fit") { title }
        h2(class: "text-lg px-2 py-1 bg-base-100 bg-opacity-90 max-w-fit") { subtitle } if subtitle
      end
    end

    section(class: "container-lg") do
      div(class: "prose") { body_template }
    end

    section(class: "bg-base-200 p-container") do
      div(class: "my-container gap-container flex flex-col") do
        hgroup(class: "text-center") do
          h2(class: "text-4xl font-bold") { "More projects" }
          h3(class: "text-2xl") { "If you feeling like conquering the world, these other projects will help you get even more organized" }
        end

        div(class: "cards") do
          other_projects.sample(3).each { render Components::Card::Page.new(page: it) }
        end
      end
    end
  end

  def other_projects
    @page.parent.children.reject { it.request_path == @page.request_path }
  end
end
