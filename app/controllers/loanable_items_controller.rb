# Items on a borrowing list.
class LoanableItemsController < AccountController
  before_action do
    @loanable_item = LoanableItem.find_resource(params[:id])
    @account = @loanable_item.account
    authorize @loanable_item
  end

  class Show < Views::Dashboard
    register_value_helper :policy

    attr_accessor :loanable_item

    def title = @loanable_item.name
    def icon = @loanable_item.item.icon
    def navigation_key = "Borrowing"

    def breadcrumb_template
      Breadcrumb do |it|
        it.crumb { show(@account, :name) }
        it.crumb { show(@loanable_item.loanable_list, :name) }
        it.crumb { @loanable_item.name }
      end
    end

    def toolbar_template(bar)
      bar.action "View item", item_path(@loanable_item.item), icon: "shippingbox"
      bar.more "Remove from borrowing list", @loanable_item, icon: "trash", method: :delete, confirm: "Remove this from the borrowing list? The item won't be deleted." if policy(@loanable_item).destroy?
    end

    def view_template
      p do
        plain "#{@loanable_item.user.name} made #{@loanable_item.name} available to be borrowed "
        local_time_ago @loanable_item.created_at
      end
    end
  end

  def show
    # People that the list is shared with only see the list.
    return redirect_to @loanable_item.loanable_list unless policy(@account).show?

    render component
  end

  def destroy
    @loanable_item.destroy
    redirect_to @loanable_item.loanable_list, notice: "Removed from borrowing list"
  end
end
