module Items::Templates
  class ContainersController < BaseController
    class New < BaseController::New
      def title = "Add container"
    end

    class Form < BaseController::Form
      ICONS = %w[
        folder open-folder closed-cardboard-box open-cardboard-box open-full-cardboard-box book-shelf
        closet fridge backpack chest safe paper-inbox
        room shipping-container sack-of-flour packaging-box filing-cabinet bankers-box
        box-of-photos one-pocket-folder two-pocket-folder hard-drive doctors-bag purse
        trash objects
      ].freeze
    end

    private
      def defaults = { container: true, icon_key: "folder" }
  end
end
