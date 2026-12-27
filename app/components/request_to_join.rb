class Components::RequestToJoin < Components::Base
  def initialize(account)
    @account = account
  end

  def view_template
    a(href: account_member_requests_path(@account), data_turbo_method: :post, class: "btn btn-primary self-start") { "Request to join account" }
  end
end
