require "rails_helper"

RSpec.describe "Accounts", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user, name: "Maple Street") }
  let(:other_account) { create(:account, name: "Theirs") }
  let(:member) { account.add_user(create(:user)) }

  before { sign_in user }

  describe "GET /accounts" do
    it "lists the user's accounts" do
      account
      get accounts_path
      expect(response.body).to include("Maple Street")
    end

    it "doesn't list other accounts" do
      other_account
      get accounts_path
      expect(response.body).not_to include("Theirs")
    end
  end

  describe "GET /accounts/:id" do
    it "shows the account" do
      get account_path(account)
      expect(Nokogiri::HTML5(response.body).at_css("h1 + p").text).to eq("0 things, 0 people")
    end

    it "offers an upgrade on the free plan" do
      get account_path(account)
      expect(response.body).to include(new_account_payment_path(account))
    end

    it "doesn't offer an upgrade on the paid plan" do
      create(:subscription, account: account, user: user, plan_type: "HomePlan")
      get account_path(account)
      expect(response.body).not_to include(new_account_payment_path(account))
    end

    it "updates when the account changes" do
      get account_path(account)
      expect(response.body).to include('name="turbo-refresh-method" content="morph"')
    end

    it "is forbidden for other accounts" do
      get account_path(other_account)
      expect(response).to have_http_status(:forbidden)
    end

    it "asks signed-out people to log in" do
      delete session_path
      get account_path(account)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /accounts/:id" do
    it "renames the account" do
      patch account_path(account), params: { account: { name: "Oak Avenue" } }
      expect(account.reload.name).to eq("Oak Avenue")
    end

    it "shows the form again when it's invalid" do
      patch account_path(account), params: { account: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden for members" do
      sign_in member
      patch account_path(account), params: { account: { name: "Mine now" } }
      expect(account.reload.name).to eq("Maple Street")
    end
  end

  describe "DELETE /accounts/:id" do
    it "deletes the account" do
      delete account_path(account)
      expect(Account.exists?(account.id)).to be(false)
    end

    it "is forbidden for members" do
      sign_in member
      delete account_path(account)
      expect(Account.exists?(account.id)).to be(true)
    end

    context "with a subscription" do
      before do
        create(:item, account: account, user: user)
        create(:subscription, account: account, user: user)
        delete account_path(account)
      end

      it "explains why it can't be deleted" do
        follow_redirect!
        expect(response.body).to include("so it can&#39;t be deleted yet")
      end

      it "keeps everything in the account" do
        expect(account.items.count).to eq(1)
      end
    end
  end

  describe "creating an account" do
    let(:new_account) { user.owned_accounts.last }

    it "creates a blank account" do
      post accounts_templates_blank_path, params: { account_template_blank: { name: "Storage unit" } }
      expect(new_account.name).to eq("Storage unit")
    end

    it "creates a home with the rooms that were picked" do
      post accounts_templates_home_path, params: { account_template_home: { name: "Home", bedrooms: "1", kitchen: "1", garage: "0", family_room: "0", basement: "0" } }
      expect(new_account.items.roots.pluck(:name)).to contain_exactly("Master bedroom", "Kitchen")
    end

    it "emails people who create a home" do
      expect { post accounts_templates_home_path, params: { account_template_home: { name: "Home", bedrooms: "0" } } }
        .to change(ActionMailer::Base.deliveries, :count).by(2)
    end

    it "limits the number of bedrooms" do
      post accounts_templates_home_path, params: { account_template_home: { name: "Home", bedrooms: "100000" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "creates an office with the rooms that were picked" do
      post accounts_templates_office_path, params: { account_template_office: { name: "Office", office_supply_closet: "0", storage_room: "1", break_room_pantry: "0" } }
      expect(new_account.items.pluck(:name)).to eq([ "Storage room" ])
    end

    it "shows the form again without a name" do
      post accounts_templates_blank_path, params: { account_template_blank: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "GET /launch" do
    it "starts people without an account" do
      get "/launch/items"
      expect(response).to redirect_to(new_account_url)
    end

    it "opens the only account" do
      account
      get launch_path
      expect(response).to redirect_to(account_items_url(account))
    end

    it "asks which account to open" do
      account
      create(:account, user: user)
      get launch_path
      expect(response).to redirect_to(accounts_url)
    end

    { "profile" => :user_url, "items" => :account_items_url, "people" => :account_people_url, "move" => :account_move_url }.each do |destination, url|
      it "opens #{destination}" do
        account
        get "/launch/#{destination}"
        expect(response).to redirect_to(public_send(url, destination == "profile" ? user : account))
      end
    end

    it "asks signed-out people to log in" do
      delete session_path
      get launch_path
      expect(response).to redirect_to(new_session_url)
    end
  end
end
