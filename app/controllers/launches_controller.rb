# Sends people to the right place in their account, so help pages and emails can link to
# `/launch/items` without knowing which account somebody has.
class LaunchesController < ApplicationController
  skip_security!
  before_action do
    next if logged_in?

    # Siri and the like ask for words or a file, not a page to sign in on.
    if request.format.html?
      redirect_to new_session_url
    else
      render plain: "Open Thingybase and sign in first.", status: :unauthorized
    end
  end

  def show
    # The account somebody used last, so Siri files a label where they've been working.
    accounts = policy_scope(Account).order(updated_at: :desc, id: :asc)
    account = accounts.first

    redirect_to case params[:destination]
    when "profile" then user_url(current_user)
    when "items", "people", "move"
      account ? [ account, params[:destination].to_sym ] : new_account_url
    when "search"
      account ? account_search_url(account, search: params[:search]) : new_account_url
    when "label"
      account ? new_account_label_url(account) : new_account_url
    else
      if account.nil? then new_account_url
      elsif accounts.count == 1 then account_items_url(account)
      else accounts_url
      end
    end
  end
end
