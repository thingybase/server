class AccountTemplate::Home < AccountTemplate
  MAXIMUM_BEDROOMS = 20

  boolean_attr_accessor :kitchen, :garage, :basement, :family_room
  attr_accessor :bedrooms

  validates :bedrooms, numericality: { only_integer: true, in: 0..MAXIMUM_BEDROOMS }

  def build
    bedrooms.to_i.times do |n|
      builder.container n.zero? ? "Master bedroom" : "Bedroom #{n}", icon_key: "empty-bed" do |bedroom|
        bedroom.container "Closet", icon_key: "closet"
      end
    end

    if kitchen
      builder.container "Kitchen", icon_key: "tableware" do |kitchen|
        kitchen.container "Refrigerator", icon_key: "fridge"
      end
    end

    if garage
      builder.container "Garage", icon_key: "garage" do |garage|
        garage.container "Shelf" do |shelf|
          shelf.container "Top shelf"
          shelf.container "Middle shelf"
          shelf.container "Bottom shelf"
        end
      end
    end

    builder.container "Family room", icon_key: "sofa-with-buttons" if family_room
    builder.container "Basement" if basement
  end
end
