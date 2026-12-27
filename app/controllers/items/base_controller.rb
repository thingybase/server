module Items
  # Base for pages about one item that its account's members can see.
  class BaseController < AccountController
    before_action do
      @item = Item.find_resource(params[:item_id])
      @account = @item.account
      authorize @item, :show?
    end
  end
end
