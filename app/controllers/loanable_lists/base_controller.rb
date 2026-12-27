module LoanableLists
  # Base for managing a list, which only the account's members can do. People the list is
  # shared with can't.
  class BaseController < AccountController
    before_action do
      @loanable_list = LoanableList.find_resource(params[:loanable_list_id])
      @account = @loanable_list.account
      authorize @account, :show?
    end

    class View < Views::Dashboard
      attr_accessor :loanable_list

      def title = @loanable_list.name
      def icon = "heart"
      def navigation_key = "Borrowing"

      def crumbs(leaf)
        Breadcrumb do |it|
          it.crumb { show(@account, :name) }
          it.crumb { show(@loanable_list, :name) }
          yield it if block_given?
          it.crumb { leaf }
        end
      end
    end
  end
end
