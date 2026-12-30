require "rails_helper"

# The sidebar as a page of its own, for the native apps.
RSpec.describe "Account sidebar", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let!(:garage) { create(:item, account: account, user: user, name: "Garage", container: true) }

  def page = Nokogiri::HTML5(response.body)

  context "when signed in" do
    before { sign_in user }

    it "lists the account's top containers" do
      get account_sidebar_path(account)
      expect(page.css("nav a[data-sidebar-row]").map(&:text)).to eq([ "Garage" ])
    end

    it "is the sidebar, not a page with one beside it" do
      get account_sidebar_path(account)
      expect(page.at_css("[data-shell-sidebar], [data-shell-pane], [data-shell-tabs]")).to be_nil
    end

    it "gives the app a button for adding items" do
      get account_sidebar_path(account)
      expect(page.at_css("header[data-shell-chrome=header] a[data-shell-item]")["href"]).to eq(new_account_item_path(account))
    end
  end

  it "turns away people who aren't signed in" do
    get account_sidebar_path(account)
    expect(response).to have_http_status(:unauthorized)
  end

  it "turns away people from other accounts" do
    sign_in create(:user)
    get account_sidebar_path(account)
    expect(response).to have_http_status(:forbidden)
  end
end
