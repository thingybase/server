module Accounts::Templates
  class HomesController < BaseController
    before_action { @template = AccountTemplate::Home.new(name: "Home", bedrooms: 2, kitchen: true) }

    class Form < Form
      def view_template
        TextField :name
        TextField :bedrooms, type: :number, hint: "How many bedrooms do you have?"
        OptionField :kitchen, hint: "Fridge, cabinets, pantry, and the works"
        OptionField :garage, hint: "Shelves and cars"
        OptionField :family_room, hint: "Where the whole family hangs out"
        OptionField :basement, hint: "A place where a lot of stuff is stored"
        Submit { "Create account →" }
      end
    end

    class New < New
      def title = "Create a home account"
      def subtitle = "Tell us a few things about your home, we'll setup the basics, then you can customize the rest"
      def icon = "home"

      def view_template
        render Form.new(@template)
      end
    end

    private
      def deliver_emails
        mailer = AccountTemplateMailer.with(account: @template.account)
        mailer.home_welcome_email.deliver_now
        mailer.home_invite_users_email.deliver_now
      end
  end
end
