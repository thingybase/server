module Items
  class ChildrenController < AccountController
    before_action do
      @container = Item.find_resource(params[:item_id])
      @account = @container.account
      authorize @container, :show?
    end

    before_action only: %i[new create] do
      @items = policy_scope(Item.where(parent: @container))
      @item = Item.new(account: @account, parent: @container, user: current_user)
      authorize @item
    end

    class View < Views::Dashboard
      attr_accessor :container

      def title = @container.name
      def icon = @container.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@container) { "Add items" }
      end
    end

    class New < View
      attr_accessor :item, :items, :created_item

      def view_template
        render Components::Items::AddForm.new(@item)
        render Components::Items::Created.new(@created_item) if @created_item
        render Components::List::Items.new(@items.container_then_item)

        div do
          a(href: templates_item_children_path(@container), class: "btn btn-outline") { "Create item from a template..." }
        end
      end
    end

    class Templates < View
      def title = "Add to #{@container.name}"

      def view_template
        div do
          card "Container", new_item_templates_container_path(@container), icon: "folder",
            detail: "Shelves, boxes, folders, or anything you put items into"
          card "Item", new_item_templates_item_path(@container), icon: "object",
            detail: "Add a basic item to this folder"
          card "Perishable", new_item_templates_perishable_path(@container), icon: "tag",
            detail: "Add something that expires"
        end
      end

      def card(name, url, icon:, detail:)
        render Components::List::Card.new(name, url, icon:) do |card|
          card.detail { detail }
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
