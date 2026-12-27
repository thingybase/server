# Ideas for people who just set up their home.
class Views::AccountTemplateMailer::HomeWelcome < Views::Base
  def initialize(account)
    @account = account
  end

  def view_template
    p { "Welcome to your new #{@account.name} account on Thingybase. You probably poked around a bit, added a few things, and might be wondering, \"now what?\"" }
    p { "Here's a few ideas:" }

    p do
      strong { a(href: page_url("projects")) { "See how others use it" } }
      plain ". Get a few ideas for how you can organize stuff like your "
      a(href: page_url("projects/deep-freezer-inventory")) { "fridge & freezer" }
      plain " or "
      a(href: page_url("projects/cabinets")) { "cabinets, dressers, & drawers" }
      plain "."
    end

    p do
      strong { a(href: page_url("help/users")) { "Add family members" } }
      plain ". We sent you another email with an invitation link that you can forward to people in your family. When they open the link, we'll ask for their name and email, then ask you to confirm their addition to your account."
    end

    p do
      strong { a(href: page_url("help/printers")) { "Start labeling" } }
      plain ". Print labels from your computer or phone and put them on boxes, shelves, or whatever to get things a bit more organized."
    end

    p do
      a(href: "mailto:support@thingybase.com?subject=Hey%21") { "Say hello" }
      plain ". If you have a question about how something works or have an awesome idea for something you'd like to see in Thingybase reply to this email and pour your heart out."
    end
  end
end
