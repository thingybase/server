class AccountTemplate::Office < AccountTemplate
  boolean_attr_accessor :office_supply_closet, :break_room_pantry, :storage_room

  def build
    builder.container "Office supply closet", icon_key: "closet" if office_supply_closet
    builder.container "Break room snacks", icon_key: "coffee-cup" if break_room_pantry
    builder.container "Storage room", icon_key: "door-opened" if storage_room
  end
end
