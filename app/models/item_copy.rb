class ItemCopy < ApplicationModel
  attr_accessor :number_of_copies

  # More than this at once is a mistake, or somebody trying to tie up the database.
  MAXIMUM = 100

  validates :number_of_copies, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: MAXIMUM }
  validates :item, presence: true
  validate :copyable
  validate :room_for_copies, if: :item

  delegate :account, :account_id, :user, :user=, to: :item

  def save
    return false if invalid?

    Item.transaction do
      Integer(number_of_copies).times { copies << persist_copy! }
      copies.freeze # Make sure we don't call this again and create more copies.
    end
  end

  def item
    @item ||= Item.find_by_id(@item_id)
  end

  def item=(item)
    @item_id = item&.id
    @item = item
  end

  def item_id=(item_id)
    @item = nil
    @item_id = item_id
  end

  def item_id
    @item_id ||= item&.id
  end

  def all
    copies + [ item ]
  end

  def copies
    @_copies ||= []
  end

  private

  def copyable
    errors.add(:item, "has already been copied") if copies.frozen?
  end

  def room_for_copies
    limit = account.plan.items
    return if Integer(number_of_copies, exception: false).to_i <= limit.remaining

    errors.add(:number_of_copies, "can't be more than #{limit.remaining.clamp(0..)}, because your plan is limited to #{limit.maximum} items")
  end

  def persist_copy!
    duplicate.tap(&:save!)
  end

  def duplicate
    item.dup.tap do |i|
      # Nil fields that need to remain unique and be auto-generated.
      i.id = i.uuid = nil
      # What's inside of a container isn't copied.
      i.items_count = i.containers_count = 0
    end
  end
end
