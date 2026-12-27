module Items
  # Puts an item on the account's borrowing list.
  class LoanableItemsController < BaseController
    before_action do
      if @item.loanable_item
        redirect_to @item.loanable_item
      elsif @account.loanable_list.nil?
        redirect_to new_account_loanable_list_url(@account), alert: "Create a borrowing list first"
      end
    end

    before_action do
      @loanable_item = LoanableItem.new(item: @item, loanable_list: @account.loanable_list, account: @account, user: current_user)
      authorize @loanable_item
    end

    class Form < DataForm
      def view_template
        p(class: "text-error", role: "alert") { model.errors.full_messages.to_sentence } if model.errors.any?
        Submit { "Add to borrowing list" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :item, :loanable_item

      def title = @item.name
      def icon = @item.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Loan" }
      end

      def view_template
        render Form.new(@loanable_item)
      end
    end

    def create
      if @loanable_item.save
        redirect_to @loanable_item.loanable_list, notice: "Added to borrowing list"
      else
        unprocessable New
      end
    end
  end
end
