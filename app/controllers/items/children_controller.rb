module Items
  class ChildrenController < AccountController
    before_action do
      @container = Item.find_resource(params[:item_id])
      @account = @container.account
      authorize @container, :show?
    end

    before_action do
      @items = policy_scope(Item.where(parent: @container))
      @item = Item.new(account: @account, parent: @container, user: current_user)
      authorize @item
    end

    before_action :require_room_for_items

    class New < Views::Dashboard
      attr_accessor :container, :item, :items, :created_item

      def title = @container.name
      def icon = @container.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@container) { "Add items" }
      end

      def view_template
        render Components::Items::AddForm.new(@item)
        render Components::Items::Created.new(@created_item) if @created_item
        render Components::Items::List.new(@items.container_then_item)

        div do
          a(href: item_templates_path(@container), class: "btn btn-outline") { "Create item from a template..." }
        end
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
  end
end
