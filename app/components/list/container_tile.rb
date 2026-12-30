# frozen_string_literal: true

# A room, shelf or box to open, with how much is inside it.
class Components::List::ContainerTile < Components::Base
  def initialize(container)
    @container = container
  end

  def view_template
    link_to(@container, data: { shell: "push" }, class: "flex flex-row items-center gap-3 rounded-box border border-base-300 p-2.5 transition-colors hover:border-base-content/30 hover:bg-base-200") do
      div(class: "flex size-10 shrink-0 items-center justify-center rounded-field bg-base-200") do
        render Components::Icon.new(@container.icon, class: "w-5")
      end
      div(class: "min-w-0 flex-1") do
        div(class: "truncate font-medium") { @container.name }
        div(class: "truncate text-sm text-base-content/60") { Components::List::ItemCard.contents(@container) }
      end
    end
  end
end
