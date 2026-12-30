# Explains why more items can't be added, and what to do about it.
class Components::Items::LimitReached < Components::Base
  include Components::Shortcuts

  def initialize(account)
    @account = account
    @plan = account.plan
  end

  def view_template
    div(class: "card border border-base-300") do
      div(class: "card-body items-start gap-4") do
        h2(class: "text-lg font-semibold") { "#{@account.name} is full" }
        p { "Your plan is limited to #{pluralize @plan.items.maximum, "item"}, and you have #{@plan.items.quantity}. Everything you've added is safe, and you can still find, edit, move, and delete it." }
        p { "To add more, upgrade to Thingybase Home Plus or delete items you don't need." }
        LinkButton(new_account_payment_path(@account), :primary) { "Upgrade now →" } if @plan.upgrade
      end
    end
  end
end
