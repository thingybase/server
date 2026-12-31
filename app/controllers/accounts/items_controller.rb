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

      def subtitle
        containers = @items.container.count
        [ pluralize(@items.item.count, "item"), (pluralize(containers, "container") if containers.positive?) ].compact.join(" in ")
      end
      def icon = "chest-open"

      def toolbar_template(bar)
        bar.primary "Add items", new_account_item_path(@account)
        bar.action "Select", new_account_items_batch_path(@account), icon: "checkmark.circle"
        bar.scan account_search_path(@account)
      end

      def view_template
        shortcuts_template
        # A wide window has search in its sidebar.
        div(class: "md:hidden") { render Components::SearchField.new(placeholder: "Search #{@account.name}", url: account_search_path(@account)) }
        expiring_template
        render Components::Items::List.new(@items.roots.container_then_item)
      end

      # A phone in the hand is a scanner and a label maker, so those come first on one.
      # Scan waits in a template that `native.js` opens where there's a camera.
      def shortcuts_template
        div(class: "flex flex-row gap-2 md:hidden") do
          template(data: { scan: true }) do
            Tile("Scan a label", account_search_path(@account), icon: "camera", present: nil, class: "flex-1", data: { scan: true })
          end
          Tile("New label", new_account_label_path(@account), icon: "tags", class: "flex-1")
        end
      end

      def expiring_template
        expiring = @items.expiring_soon.includes(:parent)
        return if expiring.empty?

        Section("Use these soon") do
          Panel { expiring.each { |item| render Components::Items::Row.new(item, parent: true) } }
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
        a(href: account_items_templates_path(@account), class: "link self-start text-sm text-base-content/60") { "Or start from a template" }

        Section("In #{@account.name}") { render Components::Items::List.new(@items.roots.container_then_item) }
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
            csv << [ cell(item.name), item_url(item), cell(item.parent&.name || @account.name), item.created_at, item.updated_at, item.expires_at ]
          end
        end
      end

      # A name that starts like a formula would run as one in a spreadsheet, so it's quoted.
      def cell(text) = text.to_s.match?(/\A[=+\-@\t\r]/) ? "'#{text}" : text

      # Tracked by `ResourceAnalytics`.
      def resource = @item
  end
end
