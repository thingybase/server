module Items
  # Kinds of items to pick from when adding to a container.
  class TemplatesController < AccountController
    before_action do
      @container = Item.find_resource(params[:item_id])
      @account = @container.account
      authorize @container, :show?
      skip_policy_scope # Nothing is loaded except the container.
    end

    class Index < Views::Dashboard
      attr_accessor :container

      def title = "Add to #{@container.name}"
      def icon = @container.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@container) { "Add items" }
      end

      def view_template
        div do
          template "Container", new_item_templates_container_path(@container), icon: "folder",
            detail: "Shelves, boxes, folders, or anything you put items into"
          template "Item", new_item_templates_item_path(@container), icon: "object",
            detail: "Add a basic item to this folder"
          template "Perishable", new_item_templates_perishable_path(@container), icon: "tag",
            detail: "Add something that expires"
        end
      end

      def template(name, url, icon:, detail:)
        render Components::List::Card.new(name, url, icon:) do |card|
          card.detail { detail }
        end
      end
    end
  end
end
