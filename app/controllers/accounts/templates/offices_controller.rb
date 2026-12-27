module Accounts::Templates
  class OfficesController < BaseController
    before_action { @template = AccountTemplate::Office.new(name: "Office", office_supply_closet: true, storage_room: true) }

    class Form < Form
      def view_template
        TextField :name
        OptionField :office_supply_closet, hint: "Paper, pens, pencils, paperclips, and other supplies"
        OptionField :storage_room, hint: "The room where you keep all the bigger stuff"
        OptionField :break_room_pantry, hint: "Snacks, drinks, chips, candy, coffee, and more"
        Submit { "Create account" }
      end
    end

    class New < New
      def title = "Create a new office account"
      def subtitle = "Tell us a few things, we'll setup the basics, then you can customize the rest."
      def icon = "home-office"

      def view_template
        render Form.new(@template)
      end
    end
  end
end
