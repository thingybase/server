# frozen_string_literal: true

# A place to go, as a box to press: an icon, a name, and a line about it.
#
#   Tiles { Tile("Garage", item_path(garage), icon: "garage") { "3 items" } }
#
# `Tile::Tall` stands the icon over the name, for the few big things to do on a phone.
class Components::Tile < Components::Base
  def initialize(title, link, icon: nil, present: "push", **attributes)
    @title = title
    @link = link
    @icon = icon
    @attributes = mix({ data: { shell: present } }, attributes)
  end

  def view_template(&about)
    link_to(@link, **mix({ class: "flex flex-row items-center gap-3 rounded-box border border-base-300 p-2.5 transition-colors hover:border-base-content/30 hover:bg-base-200" }, @attributes)) do
      if @icon
        div(class: "flex size-10 shrink-0 items-center justify-center rounded-field bg-base-200") do
          render Components::Icon.new(@icon, class: "w-5")
        end
      end
      div(class: "min-w-0 flex-1") do
        div(class: "truncate font-medium") { @title }
        div(class: "truncate text-sm text-base-content/60", &about) if about
      end
    end
  end

  class Tall < self
    def view_template
      link_to(@link, **mix({ class: "flex flex-1 flex-col items-start gap-3 rounded-box border border-base-300 p-4 font-medium transition-colors hover:bg-base-200 active:bg-base-200" }, @attributes)) do
        render Components::Icon.new(@icon, class: "w-7") if @icon
        plain @title
      end
    end
  end
end
