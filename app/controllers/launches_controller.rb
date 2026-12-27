# Sends people to the right place in their account, so help pages and emails can link to
# `/launch/items` without knowing which account somebody has.
class LaunchesController < ApplicationController
  skip_security!
  before_action { redirect_to new_session_url unless logged_in? }

  def show
    accounts = policy_scope(Account)
    account = accounts.first

    redirect_to case params[:destination]
    when "profile" then user_url(current_user)
    when "items", "people", "move"
      account ? [ account, params[:destination].to_sym ] : new_account_url
    else
      if account.nil? then new_account_url
      elsif accounts.count == 1 then account_items_url(account)
      else accounts_url
      end
    end
  end
end
