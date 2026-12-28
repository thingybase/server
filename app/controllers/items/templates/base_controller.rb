module Items::Templates
  # Adds a kind of item to a container, or to the account when there isn't one. Subclasses
  # define `New` for its title, `Form` for its fields and icons, and `defaults`.
  class BaseController < AccountController
    before_action do
      @container = Item.find_resource(params[:item_id]) if params.key?(:item_id)
      @account = @container ? @container.account : Account.find_resource(params[:account_id])
      authorize @container || @account, :show?
    end

    before_action do
      @item = Item.new(account: @account, parent: @container, user: current_user, **defaults)
      authorize @item
    end

    before_action :require_room_for_items

    class New < Views::Dashboard
      attr_accessor :container, :form

      def icon = @container ? @container.icon : @form.model.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@container) { title } if @container
      end

      def view_template
        render @form
      end
    end

    class Form < DataForm
      def view_template
        name_template
        IconField :icon_key, ::Icon.all(keys: self.class::ICONS), label: "Icon"
        Submit { "Create" }
      end

      def name_template
        TextField :name
      end
    end

    def new
      @form = form
      render component
    end

    def create
      if save form
        flash[:created_item] = @item.id
        redirect_to @container ? new_item_child_url(@container) : @item
      else
        @form = form
        unprocessable self.class::New
      end
    end

    private
      def form = self.class::Form.new(@item)
  end
end
