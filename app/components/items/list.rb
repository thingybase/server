# frozen_string_literal: true

# What's in an account or a container: the containers as tiles to open, then the items in rows.
class Components::Items::List < Components::Base
  def initialize(items)
    @items = items
  end

  def view_template
    return empty_template if @items.empty?

    containers, items = @items.partition(&:container)

    div(class: "flex flex-col gap-6") do
      if containers.any?
        Tiles { containers.each { |container| Tile(container.name, container, icon: container.icon) { container.contents } } }
      end

      if items.any?
        Panel { items.each { |item| render Components::Items::Row.new(item) } }
      end
    end
  end

  private

  def empty_template
    EmptyList do |list|
      list.title { "Nothing here yet" }
      list.message { "Containers and items show up here once they're added." }
    end
  end
end
