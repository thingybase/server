# All of the icons that items can have.
class IconsController < SuperviewController
  skip_security!

  class Index < Views::App
    register_output_helper :local_time_ago

    attr_accessor :icons

    def title = "Icons"

    def view_template
      section(class: "container-lg") do
        render Components::PageTitle.new(title:, subtitle: "Custom icons available in Thingybase")

        div(class: "grid grid-cols-2 md:grid-cols-4 gap-8") do
          @icons.each do |icon|
            div do
              render Components::Icon.new(icon.key, class: "w-24 mb-4")
              strong(class: "block") { icon.name }
              p { icon.key }
              p(class: "text-sm opacity-75") do
                plain "Updated "
                local_time_ago icon.updated_at
              end
            end
          end
        end
      end
    end
  end

  def index
    @icons = Icon.all
    render component
  end
end
