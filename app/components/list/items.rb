# What's in an account or a container: the containers as tiles to open, then the items in rows.
class Components::List::Items < Components::List::Base
  def view_template
    return empty_template if @items.empty?

    containers, items = @items.partition(&:container)

    div(class: "flex flex-col gap-6") do
      if containers.any?
        div(class: "grid grid-cols-1 gap-2 sm:grid-cols-2 lg:grid-cols-3") do
          containers.each { |container| render Components::List::ContainerTile.new(container) }
        end
      end

      if items.any?
        div(class: "rounded-box border border-base-300 px-4") do
          items.each { |item| render Components::List::ItemCard.new(item:) }
        end
      end
    end
  end

  private

  def empty_template
    render Components::EmptyList.new do |list|
      list.title { "Nothing here yet" }
      list.message { "Containers and items show up here once they're added." }
    end
  end
end
