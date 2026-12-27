# Trail from the account down to an item. A block adds a last crumb.
class Components::Items::Breadcrumb < Components::Base
  def initialize(item)
    @item = item
  end

  def view_template
    render Components::Breadcrumb.new do |it|
      it.crumb { a(href: account_items_path(@item.account)) { @item.account.name } }
      @item.self_and_ancestors.reverse.each do |item|
        it.crumb { show(item, :name) }
      end
      it.crumb { yield } if block_given?
    end
  end
end
