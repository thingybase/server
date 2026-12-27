module Items::Templates
  class RoomsController < BaseController
    class New < BaseController::New
      def title = "Add a room"
    end

    class Form < BaseController::Form
      ICONS = %w[
        room book-shelf closet fridge safe paper-inbox
        shipping-container doctors-bag purse trash objects home-office
        small-business-store-front home log-cabin television-tube charcole-grill kitchen-pot
        bunk-bed empty-bed spin-bike door-opened small-car truck
        sedan garage city-buildings farm-field toilet-bowl paint-palette
        dog-house livingroom-sofa buffet easel
      ].freeze

      NAMES = [
        "Backyard", "Barn", "Basement", "Bathroom",
        "Bedroom", "Cellar", "Closet", "Den",
        "Dining room", "Downstairs", "Exercise room", "Family room",
        "Foyer", "Frontyard", "Game room", "Garage",
        "Hallway", "Kids room", "Kitchen", "Library",
        "Living room", "Master bedroom", "Office", "Pantry",
        "Playroom", "Shed", "Storage", "Studio",
        "Study", "Theater", "Upstairs", "Workshop"
      ].freeze

      def name_template
        SelectField :name, [ nil, *NAMES ]
      end
    end

    private
      def defaults = { container: true, icon_key: "room" }
  end
end
