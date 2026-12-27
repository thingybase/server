module Items
  # Does something with lots of a container's items at once.
  class BatchesController < BaseController
    include BatchActions

    class New < BatchActions::New
      attr_accessor :item

      def title = @item.name
      def icon = @item.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Select items" }
      end
    end

    private
      def items = @item.children.container_then_item
      def deleted_url = item_url(@item)
  end
end
