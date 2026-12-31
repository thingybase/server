# Trail from the account down to what holds an item: the title under it names the item.
# A block adds a last crumb, for a page about the item, and then the item is in the trail.
class Components::Items::Breadcrumb < Components::Base
  def initialize(item)
    @item = item
  end

  def view_template
    render Components::Breadcrumb.new do |it|
      it.crumb { a(href: account_items_path(@item.account)) { @item.account.name } }
      trail = block_given? ? @item.self_and_ancestors : @item.ancestors
      trail.reverse.each do |item|
        it.crumb { show(item, :name) }
      end
      it.crumb { yield } if block_given?
    end
  end
end
