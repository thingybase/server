module Items
  class IconsController < BaseController
    before_action { authorize @item }

    class Form < DataForm
      def view_template
        IconField :icon_key, ::Icon.all, label: "Icon"
        Submit { "Save" }
      end
    end

    class Edit < Views::Dashboard
      attr_accessor :item

      def title = @item.name
      def icon = @item.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Change icon" }
      end

      def view_template
        render Form.new(@item)
      end
    end

    def update
      if save Form.new(@item)
        redirect_to @item, notice: "Icon updated"
      else
        @item.restore_attributes # The page can't show an icon that doesn't exist.
        unprocessable Edit
      end
    end
  end
end
