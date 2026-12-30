# What to do next with an item that was just added.
class Components::Items::Created < Components::Base
  def initialize(item)
    @item = item
  end

  def view_template
    p(role: "status", class: "flex flex-row flex-wrap gap-x-3 text-sm") do
      span { "#{@item.name} created" }
      show(@item, class: "link") { "View" }
      edit(@item, class: "link") { "Edit" }
      a(href: new_item_copy_path(@item), class: "link") { "Copy" }
    end
  end
end
