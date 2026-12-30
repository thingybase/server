module Accounts
  class ItemsController < BaseController
    include ResourceAnalytics

    before_action do
      @items = policy_scope(@account.items)
    end

    before_action only: %i[new create] do
      @item = Item.new(account: @account, user: current_user)
      authorize @item
    end

    before_action :require_room_for_items, only: %i[new create]

    class Index < Views::Dashboard
      attr_accessor :items

      # Expiring within this long shows at the top of the page.
      SOON = 30.days

      def subtitle = "#{pluralize @items.item.count, "item"} in #{pluralize @items.container.count, "container"}"
      def icon = "chest-open"

      def toolbar_template(bar)
        bar.primary "Add items", new_account_item_path(@account)
        bar.action "Select", new_account_items_batch_path(@account), icon: "checkmark.circle"
        bar.scan account_search_path(@account)
      end

      def view_template
        shortcuts_template
        render Components::SearchField.new(placeholder: "Search #{@account.name}", url: account_search_path(@account))
        expiring_template
        render Components::List::Items.new(@items.roots.container_then_item)
      end

      # A phone in the hand is a scanner and a label maker, so those come first on one.
      # Scan waits in a template that `native.js` opens where there's a camera.
      def shortcuts_template
        div(class: "flex flex-row gap-2 md:hidden") do
          template(data: { scan: true }) do
            shortcut "Scan a label", account_search_path(@account), icon: "camera", data: { scan: true }
          end
          shortcut "New label", new_account_label_path(@account), icon: "tags", data: { shell: "push" }
        end
      end

      def shortcut(text, url, icon:, **)
        a(href: url, class: "flex flex-1 flex-col items-start gap-3 rounded-box border border-base-300 p-4 font-medium active:bg-base-200", **) do
          render Components::Icon.new(icon, class: "w-7")
          plain text
        end
      end

      def expiring_template
        expiring = @items.where(expires_at: ..SOON.from_now).order(:expires_at).includes(:parent)
        return if expiring.empty?

        section(class: "flex flex-col gap-2") do
          h2(class: "text-sm font-medium text-base-content/60") { "Use these soon" }
          div(class: "rounded-box border border-base-300 px-4") do
            expiring.each { |item| render Components::List::ItemCard.new(item:, is_parent_visible: true) }
          end
        end
      end
    end

    class New < Views::Dashboard
      attr_accessor :item, :items, :created_item

      def subtitle = "Add an item or container"
      def icon = "chest-open"

      def view_template
        render Components::Items::AddForm.new(@item)
        render Components::Items::Created.new(@created_item) if @created_item
        render Components::List::Items.new(@items.roots.container_then_item)

        div do
          a(href: account_items_templates_path(@account), class: "btn btn-outline") { "Create item from a template..." }
        end
      end
    end

    def index
      respond_to do |format|
        format.html { render component }
        format.csv { send_data spreadsheet, filename: "items.csv", type: "text/csv" }
      end
    end

    def new
      @created_item = created_item
      # Keep adding the same type of thing until told otherwise.
      @item.container = @created_item&.container
      render component
    end

    def create
      if save Components::Items::AddForm.new(@item)
        flash[:created_item] = @item.id
        redirect_to action: :new
      else
        unprocessable New
      end
    end

    private
      def spreadsheet
        CSV.generate do |csv|
          csv << [ "Name", "URL", "Container", "Created at", "Updated at", "Expires at" ]
          @items.includes(:parent).each do |item|
            csv << [ item.name, item_url(item), item.parent&.name || @account.name, item.created_at, item.updated_at, item.expires_at ]
          end
        end
      end

      # Tracked by `ResourceAnalytics`.
      def resource = @item
  end
end
