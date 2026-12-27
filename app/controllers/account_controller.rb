# Base for pages inside an account. Set `@account` in a `before_action`, then authorize.
class AccountController < SuperviewController
  protected
    # Offers people who land on somebody else's account a way to ask to join it.
    def request_forbidden(exception)
      @member_request = MemberRequest.new(account: @account, user: current_user) if @account
      super
    end

    def account_containers
      policy_scope(@account.items.container)
    end

    # The item added by the last request, so the next page can link to it.
    def created_item
      policy_scope(Item).find_by(id: flash[:created_item]) if flash[:created_item]
    end
end
