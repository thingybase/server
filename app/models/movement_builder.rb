# This builder lets people quickly create moving labels (via movements)
# if they are not moving an existing item.
class MovementBuilder < ApplicationModel
  ITEM_ICON = "closed-cardboard-box".freeze

  attr_accessor :name
  validate :item_and_movement_are_valid

  delegate :account, :account=,
      :user, :user=,
      :move, :move=,
      :destination, :destination=,
      :destination_id, :destination_id=,
    to: :movement

  # Saves the item too, because the movement's `origin` is a new record.
  def save
    valid? && movement.save
  end

  def movement
    @movement ||= Movement.new
  end

  def self.policy_class
    MovementPolicy
  end

  private
    def item_and_movement_are_valid
      movement.origin = build_item
      [ movement.origin, movement ].each { errors.merge!(it.errors) if it.invalid? }
    end

    def build_item
      Item.new(name: name, parent: parent, account: account, user: user, icon: ITEM_ICON)
    end

    # Default container, configured by the Move#container method.
    def parent
      move.new_item_container if move.new_item_container&.container?
    end
end
