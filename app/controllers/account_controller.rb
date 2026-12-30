# Base for pages inside an account. Set `@account` in a `before_action`, then authorize.
class AccountController < SuperviewController
  protected
    # Offers people who land on somebody else's account a way to ask to join it.
    def request_forbidden(exception)
      @member_request = MemberRequest.new(account: @account, user: current_user) if @account
      super
    end

    # A `before_action` for pages that add items, after they've authorized. Accounts over the
    # limit keep everything they have; they just can't add more.
    def require_room_for_items
      return if current_plan.items.enabled?
      # Said out loud by Siri, which asks for something other than a page.
      return render(plain: "Your account is full. Open Thingybase to upgrade or make room.", status: :forbidden) unless request.format.html?

      @created_item = created_item
      render component(item_limit_view), status: :forbidden
    end

    def item_limit_view = Views::ItemLimit

    def account_containers
      policy_scope(@account.items.container)
    end

    # The item added by the last request, so the next page can link to it.
    def created_item
      policy_scope(Item).find_by(id: flash[:created_item]) if flash[:created_item]
    end
end
