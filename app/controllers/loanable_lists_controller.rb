class LoanableListsController < AccountController
  before_action do
    @loanable_list = LoanableList.find_resource(params[:id])
    @account = @loanable_list.account
    authorize @loanable_list
  end

  class Show < Views::Dashboard
    register_value_helper :policy

    attr_accessor :loanable_list, :loanable_items

    def title = @loanable_list.name
    def subtitle = "Stuff that you can loan to your friends, family, and people you trust"
    def icon = "heart"
    def navigation_key = "Borrowing"

    def toolbar_template(bar)
      bar.primary "Add items people can borrow", new_loanable_list_item_path(@loanable_list)
      bar.action "Manage sharing", loanable_list_members_path(@loanable_list), icon: "person.2"
      bar.action "Edit", [ :edit, @loanable_list ], icon: "pencil" if policy(@loanable_list).edit?
      bar.more "Delete", @loanable_list, icon: "trash", method: :delete, confirm: "Delete this list and stop sharing it? Your items won't be deleted." if policy(@loanable_list).destroy?
    end

    def view_template
      if @loanable_items.empty?
        p { "Pick items that you're willing to loan, then share this list with your friends and family." }
      else
        div do
          @loanable_items.each do |loanable|
            render Components::List::Card.new(loanable.name, loanable, icon: loanable.item.icon) do |card|
              card.detail do
                plain "Added "
                local_time_ago loanable.created_at
              end
            end
          end
        end
      end
    end
  end

  # What people the list is shared with see. They don't have access to the account.
  class Guest < Views::Focused
    attr_accessor :account, :loanable_list, :loanable_items

    def title = @loanable_list.name
    def subtitle = "Stuff you can ask #{@account.user.name} to borrow"
    def icon = "heart"

    def view_template
      if @loanable_items.empty?
        p { "There's nothing to borrow right now." }
      else
        div { @loanable_items.each { render Components::List::Card.new(it.name, icon: it.item.icon) } }
      end
    end
  end

  class Form < DataForm
    def view_template
      TextField :name
      Submit { "Save changes" }
    end
  end

  class Edit < Views::Dashboard
    attr_accessor :loanable_list

    def title = "Edit borrowing list"
    def icon = "heart"
    def navigation_key = "Borrowing"

    def view_template
      render Form.new(@loanable_list)
    end
  end

  def show
    @loanable_items = @loanable_list.loanable_items.includes(:item)
    render component(policy(@account).show? ? Show : Guest)
  end

  def update
    if save Form.new(@loanable_list)
      redirect_to @loanable_list, notice: "Borrowing list updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @loanable_list.destroy
    redirect_to @account, notice: "Borrowing list deleted"
  end
end
