module LoanableLists
  # Explains how to put items on the list, which happens from each item's page.
  class LoanableItemsController < BaseController
    class New < View
      def breadcrumb_template = crumbs("Add items")

      def view_template
        div(class: "prose") do
          p { "To add items to the borrowing list:" }

          ol do
            li do
              plain "Go to "
              a(href: account_items_path(@account)) { "Items" }
            end
            li { "Find the item you'd like to loan" }
            li { "Select “More...” from the item's page, then “Loan”" }
          end
        end

        div { LinkButton(account_items_path(@account), :primary) { "Go to items →" } }
      end
    end
  end
end
