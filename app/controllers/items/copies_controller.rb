module Items
  class CopiesController < BaseController
    include ActionView::Helpers::TextHelper

    before_action do
      @item_copy = ItemCopy.new(item: @item, number_of_copies: 1)
      @item_copy.user = current_user
      authorize @item_copy
    end

    before_action :require_room_for_items

    class Form < DataForm
      def view_template
        TextField :number_of_copies, type: :number
        Submit { "Create copies" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :item, :item_copy

      def title = @item.name
      def icon = @item.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Copy" }
      end

      def view_template
        render Form.new(@item_copy)
      end
    end

    def create
      if save Form.new(@item_copy)
        redirect_to destination, notice: "Created #{pluralize @item_copy.copies.size, "copy"} of #{@item.name}"
      else
        unprocessable New
      end
    end

    private
      # Goes to the copy, or if there's lots of them to the container they're in.
      def destination
        copies = @item_copy.copies
        copies.many? && @item.parent || copies.first
      end
  end
end
