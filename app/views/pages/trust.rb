# frozen_string_literal: true

class Views::Pages::Trust < Views::Pages::Page
  def view_template
    section(class: "container-lg") do
      title_template
      div(class: "prose") { body_template }
    end
  end
end
