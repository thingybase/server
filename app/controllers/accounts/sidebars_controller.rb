module Accounts
  # The account's sidebar as a page of its own. A browser never asks for it: the native
  # apps load it into the sidebar of a wide window, beside whatever page is open.
  class SidebarsController < BaseController
    class Show < Views::Base
      attr_accessor :account

      def view_template
        render Views::Layouts::Base.new(title: @account.name) do
          render Components::Toolbar.new do |bar|
            bar.primary "Add items", new_account_item_path(@account)
          end
          render Components::Sidebar.new(account: @account, standalone: true)
        end
      end
    end

    def show
      render component
    end
  end
end
