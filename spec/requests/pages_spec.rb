require "rails_helper"

# Loads every page in the app, so a route without a working page fails here. Routes are
# read from `config/routes.rb`; new ones are covered without touching this file.
RSpec.describe "Pages", type: :request do
  Rails.application.reload_routes_unless_loaded

  # Routes to pages that never worked. They're deleted as their controllers are ported.
  BROKEN = %w[
    accounts/invitations#index
    accounts/members#index
    accounts/templates/blanks#edit
    accounts/templates/blanks#show
    accounts/templates/homes#edit
    accounts/templates/homes#show
    accounts/templates/offices#edit
    accounts/templates/offices#show
    email_authentications#edit
    invitations#index
    invitations/responses#show
    items/labels#new
    labels/batches#show
    labels/codes#edit
    labels/codes#new
    labels/jumbo#edit
    labels/jumbo#new
    labels/standard#edit
    labels/standard#new
    launches#edit
    launches#new
    loanable_items#edit
    loanable_items#index
    loanable_items#new
    loanable_lists/loanable_items#index
    loanable_lists/loanable_list_member_requests#index
    loanable_lists/loanable_list_members#new
    members#edit
    members#index
    users#index
    users#new
  ].freeze

  # Pages that only make sense coming back from another service.
  EXTERNAL = %w[accounts/payments#show google_authorizations#show email_authentications#show].freeze

  ROUTES = Rails.application.routes.routes.select do |route|
    route.verb.include?("GET") && route.defaults[:controller] &&
      !route.defaults[:controller].match?(%r{\A(rails|active_storage|action_mailbox|blazer|turbo)/|\A(pages|vectors)\z})
  end

  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:box) { create(:item, account: account, user: user, container: true, name: "Box") }
  let(:item) { create(:item, account: account, user: user, parent: box, name: "Hammer") }
  let(:move) { create(:move, account: account, user: user) }
  let(:loanable_list) { create(:loanable_list, account: account, user: user) }

  let(:records) do
    {
      "account" => account,
      "email_authentication" => "token",
      "invitation" => create(:invitation, account: account, user: user),
      "item" => item,
      "label" => item.label,
      "loanable_item" => create(:loanable_item, loanable_list: loanable_list, item: item, account: account, user: user),
      "loanable_list" => loanable_list,
      "loanable_list_member_request" => create(:loanable_list_member_request, loanable_list: loanable_list),
      "member" => create(:member, account: account, user: user),
      "member_request" => create(:member_request, account: account),
      "move" => move,
      "movement" => create(:movement, account: account, user: user, move: move, origin: item, destination: box),
      "user" => user
    }
  end

  before do
    account
    sign_in user
  end

  def value_for(name, controller)
    case name
    when "ids" then [ item.label, box.label ].map(&:to_param).join(",")
    when "uuid" then item.uuid
    when "id" then records.fetch(controller.split("/").last.singularize).to_param
    else records.fetch(name.delete_suffix("_id")).to_param
    end
  end

  ROUTES.each do |route|
    endpoint = "#{route.defaults[:controller]}##{route.defaults[:action]}"
    path = route.path.spec.to_s.delete_suffix("(.:format)")
    next if EXTERNAL.include?(endpoint)

    it "loads #{path} (#{endpoint})" do
      pending "never worked" if BROKEN.include?(endpoint)
      get path.gsub(/:(\w+)/) { value_for($1, route.defaults[:controller]) }
      expect(response.status).to be_in([ 200, 302 ])
    end
  end

  Sitepress.site.resources.each do |page|
    it "loads the #{page.request_path} content page" do
      get page.request_path
      expect(response).to have_http_status(:ok)
    end
  end
end
