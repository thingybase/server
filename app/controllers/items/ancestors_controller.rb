module Items
  class AncestorsController < AccountController
    before_action do
      @item = Item.find_resource(params[:item_id])
      @account = @item.account
      authorize @item, :show?
      skip_policy_scope # Everything here belongs to the item that was just authorized.
    end

    class Index < Views::Dashboard
      register_output_helper :local_time_ago

      attr_accessor :item

      def title = @item.name
      def icon = @item.icon
      def subtitle = "Navigate to the container"

      def view_template
        div do
          @item.self_and_ancestors.each { render Components::List::ItemCard.new(item: it) }

          render Components::List::Card.new(@account.name, account_items_path(@account), icon: "chest-open") do |card|
            card.detail do
              plain "Created "
              local_time_ago @account.created_at
            end
          end
        end
      end
    end
  end
end
