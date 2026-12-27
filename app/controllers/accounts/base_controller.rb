module Accounts
  # Base for anything nested under an account that its members can see.
  class BaseController < AccountController
    before_action do
      @account = Account.find_resource(params[:account_id])
      authorize @account, :show?
    end
  end
end
