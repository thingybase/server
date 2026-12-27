module Accounts
  class ItemsController < AccountController
    include ResourceAnalytics

    before_action do
      @account = Account.find_resource(params[:account_id])
      authorize @account, :show?
    end

    before_action do
      @items = policy_scope(@account.items)
    end

    before_action only: %i[new create] do
      @item = Item.new(account: @account, user: current_user)
      authorize @item
    end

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
          a(href: templates_account_items_path(@account), class: "btn btn-outline") { "Create item from a template..." }
        end
      end
    end

    class Templates < Views::Dashboard
      def title = "Add to #{@account.name}"
      def icon = "chest-open"

      def view_template
        div do
          card "Container", new_account_items_templates_container_path(@account), icon: "folder",
            detail: "Shelves, boxes, folders, or anything else that stuff is put into"
          card "Item", new_account_items_templates_item_path(@account), icon: "object",
            detail: "All the important things to keep track of"
          card "Perishable", new_account_items_templates_perishable_path(@account), icon: "tag",
            detail: "Food or anything that expires"
          card "Room", new_account_items_templates_room_path(@account), icon: "room",
            detail: "Keep track of where things are located"
        end
      end

      def card(name, url, icon:, detail:)
        render Components::List::Card.new(name, url, icon:) do |card|
          card.detail { detail }
        end
      end
    end

    def index
      respond_to do |format|
        format.html { render component }
        format.csv { render :index }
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
      # Tracked by `ResourceAnalytics`.
      def resource = @item
  end
end
