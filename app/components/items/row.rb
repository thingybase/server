# frozen_string_literal: true

# An item in a list: what it is, where it's kept if that isn't plain, and when it expires.
class Components::Items::Row < Components::Row
  def initialize(item, parent: false, link: item)
    super(item.name, link || nil, icon: item.icon, present: "push")
    @item = item

    detail { plain @item.contents } if @item.container
    detail { kept_in_template } if parent && @item.parent
    aside { render Components::Items::Expiry.new(@item) } if @item.expires_at
  end

  private

  def kept_in_template
    plain "In"
    whitespace
    link_to(@item.parent) { @item.parent.name }
  end
end
