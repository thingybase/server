module Accounts
  # Creates an account's borrowing list. There's only one per account.
  class LoanableListsController < BaseController
    before_action only: %i[new create] do
      if @account.loanable_list
        redirect_to @account.loanable_list
      else
        @loanable_list = LoanableList.new(account: @account, user: current_user, name: "#{current_user.name}'s Stuff")
        authorize @loanable_list
      end
    end

    class Form < DataForm
      def view_template
        Submit { "Create borrowing list →" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :loanable_list

      def title = "Create a new borrowing list"
      def subtitle = "Share stuff with your friends, family, & people you trust"
      def icon = "heart"
      def navigation_key = "Borrowing"

      def view_template
        div(class: "prose") do
          p { "In just a few minutes you'll be able to select things from Thingybase that you'd like to make available to people you trust so they can ask to borrow it, but first we need to make sure you understand a few things:" }

          ol do
            li { "Only loan stuff to people you trust will return it. Thingybase is not responsible for recovering stuff you loan out that people won't give back." }
            li { "If you don't feel comfortable around the person who is picking up the item to borrow, don't loan it to them. Thingybase is not responsible for keeping you safe when you meet that person." }
            li { "We don't screen, vet, or verify the people you invite to your list. We give you the tools you need to add and remove people from your list, but you are responsible for who you give permission to view your list." }
          end

          p { "By continuing, you agree to the rules above and will take responsibility for keeping yourself comfortable and safe. Use your common sense, we don't want you to get hurt or lose your stuff." }
        end

        render Form.new(@loanable_list)
      end
    end

    def show
      redirect_to @account.loanable_list || new_account_loanable_list_url(@account)
    end

    def create
      if @loanable_list.save
        redirect_to @loanable_list, notice: "Borrowing list created"
      else
        unprocessable New
      end
    end
  end
end
