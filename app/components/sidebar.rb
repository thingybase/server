# Navigation for an account, down the side of every `Views::Dashboard` page.
class Components::Sidebar < Components::Base
  def initialize(account:, user:, current: nil)
    @account = account
    @user = user
    @current = current
  end

  def view_template
    div(class: "hidden md:flex flex-col p-4 bg-base-200 sticky top-0 h-screen") do
      div(class: "mb-2") do
        render Components::SearchField.new(placeholder: "Search #{@account.name}", url: account_search_path(@account))
      end

      item "Dashboard", icon: "dashboard-gauge", url: account_path(@account)
      item "Items", icon: "chest", active_icon: "chest-open", url: account_items_path(@account)
      item "People", icon: "basketball-jersey", url: account_people_path(@account)
      item "Borrowing", icon: "heart", url: account_loanable_list_path(@account) if @account.loanable_list
      item "Moving", icon: "dolly-cart", url: account_move_path(@account) if @account.move
      item "Profile", icon: "gears", url: user_path(@user)
    end
  end

  def item(text, icon:, url:, active_icon: icon)
    active = text == @current

    a(
      href: url,
      aria_current: ("page" if active),
      class: [ "p-2 flex flex-row items-center gap-2 rounded hover:bg-base-300 whitespace-nowrap", ("font-bold" if active) ]
    ) do
      render Components::Icon.new(active ? active_icon : icon)
      span { text }
    end
  end
end
