# Navigation for an account on every `Views::Dashboard` page: down the side of a wide
# window, and along the bottom of a phone.
#
# The native apps draw both parts themselves. The sections are their tabs, so each link
# says which tab it is. The containers are their sidebar, which they load as a page of its
# own from `Accounts::SidebarsController`: that's what `standalone` renders.
class Components::Sidebar < Components::Base
  include Phlex::Rails::Helpers::Request

  COLUMN = "md:sticky md:top-0 md:flex md:h-screen md:w-64 md:shrink-0 md:flex-col md:border-r md:border-base-300 md:bg-base-200"
  BAR = "fixed inset-x-0 bottom-0 z-20 flex flex-row border-t border-base-300 bg-base-100/90 px-2 pb-[env(safe-area-inset-bottom)] backdrop-blur"
  SECTIONS = "md:static md:z-auto md:flex-col md:gap-0.5 md:bg-transparent md:p-3 md:backdrop-blur-none"
  # A row of the tree. It lights when the link inside it is the current page.
  BRANCH = "flex flex-row items-center rounded-field pr-2 text-sm text-base-content/70 hover:bg-base-content/5 hover:text-base-content has-[a[aria-current=page]]:bg-base-content/10 has-[a[aria-current=page]]:font-medium has-[a[aria-current=page]]:text-base-content"
  TWIST = "flex size-6 shrink-0 items-center justify-center text-base-content/40"
  ROW = "md:flex-none md:flex-row md:gap-2.5 md:rounded-field md:px-2.5 md:py-1.5 md:text-sm md:leading-normal"
  LIT = "text-base-content/60 hover:text-base-content md:hover:bg-base-content/5 aria-[current=page]:font-medium aria-[current=page]:text-base-content md:aria-[current=page]:bg-base-content/10"

  def initialize(account:, user: nil, current: nil, container: nil, standalone: false)
    @account = account
    @user = user
    @current = current
    @container = container
    @standalone = standalone
  end

  def view_template
    # A page made for the sidebar is all sidebar, so it does not mark a part of itself as one.
    return nav(class: "p-3", aria_label: "Containers") { containers_template } if @standalone

    aside(**Hyperkit::Attributes.sidebar(pane: account_sidebar_path(@account), class: COLUMN)) do
      div(class: "hidden flex-col gap-3 p-3 md:flex") do
        a(href: accounts_path, class: "truncate px-2.5 pt-1.5 text-sm font-semibold", title: "Switch accounts") { @account.name }
        render Components::SearchField.new(placeholder: "Search", url: account_search_path(@account), size: :sm)
      end

      div(class: "hidden min-h-0 flex-1 flex-col gap-px overflow-y-auto px-3 pb-3 md:flex") do
        everything_template
        containers_template
      end

      nav(**Hyperkit::Attributes.tabs(class: [ BAR, SECTIONS ], aria_label: "Account")) do
        # In a wide window the tree above is the way around the items.
        section "Items", icon: "chest", symbol: "shippingbox", url: account_items_path(@account), class: "md:hidden"
        section "Search", icon: "telescope", symbol: "magnifyingglass", url: account_search_path(@account), class: "md:hidden"
        section "Label", icon: "tags", symbol: "tag", url: new_account_label_path(@account)
        # A phone is for scanning and labelling; people are a tap away on the dashboard.
        section "People", icon: "basketball-jersey", symbol: "person.2", url: account_people_path(@account), class: "hidden md:flex" unless phone?
        section "Borrowing", icon: "heart", symbol: "heart", url: account_loanable_list_path(@account) if @account.loanable_list
        section "Moving", icon: "dolly-cart", symbol: "box.truck", url: account_move_path(@account) if @account.move
        section "Dashboard", icon: "dashboard-gauge", symbol: "gauge.with.dots.needle.50percent", url: account_path(@account)
        section "Profile", icon: "gears", symbol: "person.crop.circle", url: user_path(@user), account: true
      end
    end
  end

  private

  # The app on an iPhone draws every tab it's given, whatever the page hides, and has
  # room for five.
  def phone? = request.user_agent.to_s.include?("iPhone")

  # `symbol` is the SF Symbol the native apps draw for the tab.
  def section(text, icon:, url:, symbol:, account: nil, class: nil)
    a(**Hyperkit::Attributes.tab(
      id: text.downcase,
      icon: symbol,
      current: text == @current,
      account: account,
      href: url,
      class: [ "flex min-w-0 flex-1 flex-col items-center gap-1 px-1 py-2 text-[0.6875rem] leading-none whitespace-nowrap", ROW, LIT, grab(class:) ]
    )) do
      render Components::Icon.new(icon, class: "w-5")
      span(class: "truncate") { text }
    end
  end

  def everything_template
    div(class: BRANCH) do
      span(class: TWIST)
      a(href: account_items_path(@account), aria_current: ("page" if @current == "Items" && !@container), class: "flex min-w-0 flex-1 flex-row items-center gap-2 py-1.5") do
        render Components::Icon.new("chest-open", class: "w-5")
        span(class: "truncate") { "Everything" }
      end
    end
  end

  # Every room, shelf and box, each inside the one that holds it. One query: the
  # containers grouped by what they're in.
  def containers_template
    @tree = @account.items.where(container: true).order(:name)
      .select(:id, :uuid, :name, :parent_id, :icon_key, :container, :items_count, :containers_count).group_by(&:parent_id)
    @open = path_to(@container)

    div(class: "flex flex-col gap-px") do
      @tree.fetch(nil, []).each { |container| branch container }
    end
  end

  # A container and the containers inside it, which fold away under it.
  def branch(container)
    inside = @tree[container.id]
    return div(class: BRANCH) { span(class: TWIST); row container } unless inside

    details(open: @open.include?(container.id)) do
      summary(class: [ BRANCH, "cursor-default list-none [&::-webkit-details-marker]:hidden" ]) do
        span(class: [ TWIST, "transition-transform [details[open]>summary>&]:rotate-90" ], aria_hidden: "true") { "›" }
        row container
      end
      div(class: "ml-3 flex flex-col gap-px border-l border-base-300 pl-1") do
        inside.each { |child| branch child }
      end
    end
  end

  def row(container)
    # From the native sidebar, `push` opens the container in the page beside it.
    a(href: item_path(container), aria_current: ("page" if container == @container), data: { sidebar_row: true, shell: "push" }, class: "flex min-w-0 flex-1 flex-row items-center gap-2 py-1.5") do
      render Components::Icon.new(container.icon, class: "w-5")
      span(class: "truncate") { container.name }
    end
    count = container.items_count + container.containers_count
    span(class: "pl-2 text-xs tabular-nums text-base-content/40") { count.to_s } if count.positive?
  end

  # The ids of this container and the ones that hold it, so the tree opens down to it.
  def path_to(container)
    containers = @tree.values.flatten.index_by(&:id)
    ids = []
    while container
      ids << container.id
      container = containers[container.parent_id]
    end
    ids
  end
end
