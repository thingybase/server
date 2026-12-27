module Accounts::Items
  # Does something with lots of an account's items at once.
  class BatchesController < Accounts::BaseController
    include BatchActions

    class New < BatchActions::New
      def subtitle = "Select items"
      def icon = "chest-open"
    end

    private
      def items = @account.items.roots.container_then_item
      def deleted_url = account_items_url(@account)
  end
end
