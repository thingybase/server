# What to do next with an item that was just added.
class Components::Items::Created < Components::Base
  def initialize(item)
    @item = item
  end

  def view_template
    p(role: "status", class: "flex flex-row gap-2") do
      span { "#{@item.name} created" }
      a(href: item_path(@item), class: "link") { "View" }
      a(href: edit_item_path(@item), class: "link") { "Edit" }
      a(href: new_item_copy_path(@item), class: "link") { "Copy" }
    end
  end
end
