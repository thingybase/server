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

      def subtitle = "All the items you want to track"
      def icon = "chest-open"

      def action_template
        LinkButton(new_account_item_path(@account), :primary) { "+ Add items" }
        LinkButton(new_account_items_batch_path(@account)) { "Select..." }
      end

      def view_template
        render Components::List::Items.new(@items.roots.container_then_item)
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
