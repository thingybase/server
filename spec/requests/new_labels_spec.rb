require "rails_helper"

# Making a label for something new, from a page or from Siri.
RSpec.describe "New labels", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }

  context "when signed in" do
    before { sign_in user }

    it "asks what the label is for" do
      get new_account_label_path(account)
      expect(response.body).to include("Make label")
    end

    it "makes the item" do
      post account_labels_path(account), params: { item: { name: "Camping gear", container: "1" } }
      expect(account.items.find_by!(name: "Camping gear")).to be_container
    end

    it "goes on to the label to print" do
      post account_labels_path(account), params: { item: { name: "Camping gear" } }
      expect(response).to redirect_to(label_standard_url(account.items.last.label))
    end

    it "hands the label over as a PDF to something that asks for one" do
      post account_labels_path(account), params: { item: { name: "Camping gear" } }, headers: { "Accept" => "application/pdf" }
      follow_redirect!
      expect(response.media_type).to eq("application/pdf")
    end

    it "asks again without a name" do
      post account_labels_path(account), params: { item: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "stops at the plan's limit" do
      Item.insert_all! Array.new(100) { { name: "Item #{it}", account_id: account.id, user_id: user.id, container: false, uuid: SecureRandom.uuid } }
      post account_labels_path(account), params: { item: { name: "One too many" } }
      expect(response).to have_http_status(:forbidden)
    end

    it "says why in words to something that didn't ask for a page" do
      post account_labels_path(account), params: { item: { name: "" } }, headers: { "Accept" => "application/pdf" }
      expect(response.body).to eq("Name can't be blank.")
    end

    it "says the account is full to something that didn't ask for a page" do
      Item.insert_all! Array.new(100) { { name: "Item #{it}", account_id: account.id, user_id: user.id, container: false, uuid: SecureRandom.uuid } }
      post account_labels_path(account), params: { item: { name: "One too many" } }, headers: { "Accept" => "application/pdf" }
      expect(response.body).to eq("Your account is full. Open Thingybase to upgrade or make room.")
    end

    it "is reached without knowing the account" do
      account
      get "/launch/label"
      expect(response).to redirect_to(new_account_label_url(account))
    end
  end

  it "turns away people who aren't signed in" do
    get new_account_label_path(account)
    expect(response).to have_http_status(:unauthorized)
  end

  it "tells Siri to have people sign in" do
    get "/launch/label", headers: { "Accept" => "text/plain" }
    expect(response).to have_http_status(:unauthorized)
  end

  it "turns away people from other accounts" do
    sign_in create(:user)
    post account_labels_path(account), params: { item: { name: "Camping gear" } }
    expect(response).to have_http_status(:forbidden)
  end
end
