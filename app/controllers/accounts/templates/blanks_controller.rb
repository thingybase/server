module Accounts::Templates
  class BlanksController < BaseController
    before_action { @template = AccountTemplate::Blank.new }

    class Form < Form
      def view_template
        TextField :name
        Submit { "Create account" }
      end
    end

    class New < New
      def title = "Create a new blank account"
      def subtitle = "Give it a name and then customize it next"
      def icon = "sheets"

      def view_template
        render Form.new(@template)
      end
    end
  end
end
