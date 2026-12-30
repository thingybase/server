class Components::List::ItemCard < Components::List::Card
  include Phlex::Rails::Helpers::TimeAgoInWords

  attr_accessor :item

  # Expiring within this long is worth a warning.
  SOON = 30.days

  # What a container holds, like "3 items, 1 container".
  def self.contents(item)
    counts = []
    counts << "#{item.items_count} #{"item".pluralize(item.items_count)}" if item.items_count.positive?
    counts << "#{item.containers_count} #{"container".pluralize(item.containers_count)}" if item.containers_count.positive?
    counts.empty? ? "Empty" : counts.join(", ")
  end

  def initialize(item:, is_parent_visible: false, link: nil)
    @item = item
    @is_parent_visible = is_parent_visible
    @link = link.nil? ? @item : link
    super(@item.name, @link, icon: @item.icon, present: "push")

    detail { plain self.class.contents(@item) } if @item.container

    if is_parent_visible?
      detail do
        plain "In"
        whitespace
        link_to(@item.parent) { @item.parent.name }
      end
    end

    aside { expiration_template } if @item.expires_at
  end

  def expired? = @item.expires_at.past?

  def expiring_soon? = @item.expires_at < SOON.from_now

  def is_parent_visible?
    @is_parent_visible && @item.parent
  end

  private

  def expiration_template
    if expired?
      span(class: "badge badge-sm badge-error") { "Expired #{time_ago_in_words @item.expires_at} ago" }
    elsif expiring_soon?
      span(class: "badge badge-sm badge-accent") { "Expires in #{time_ago_in_words @item.expires_at}" }
    else
      span(class: "text-sm text-base-content/60") { "Expires #{@item.expires_at.to_date.to_fs(:long)}" }
    end
  end
end
