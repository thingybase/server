require "rails_helper"

# Asking where something is and getting a sentence back, which is what Siri reads out.
RSpec.describe "Whereabouts", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user, name: "Home") }
  let(:garage) { create(:item, account: account, user: user, name: "Garage", container: true) }
  let(:bin) { create(:item, account: account, user: user, name: "Cable bin", container: true, parent: garage) }
  let!(:cables) { create(:item, account: account, user: user, name: "USB-C cables", parent: bin) }

  def ask(phrase) = get(account_search_path(account, search: phrase), headers: { "Accept" => "text/plain" })

  context "when signed in" do
    before { sign_in user }

    it "says which containers hold it" do
      ask "usbc cable"
      expect(response.body).to eq("USB-C cables is in Cable bin, in Garage.")
    end

    it "says when it isn't in anything" do
      create(:item, account: account, user: user, name: "Passport")
      ask "passport"
      expect(response.body).to eq("Passport isn't in a container.")
    end

    it "says when there's nothing like it" do
      ask "unicorn"
      expect(response.body).to eq("I couldn't find unicorn in Home.")
    end

    it "stops listing after a few" do
      4.times { create(:item, account: account, user: user, name: "Spare cable #{it}") }
      ask "cable"
      expect(response.body).to end_with("There are more. Search in Thingybase to see them all.")
    end

    it "looks in the account that was used last when there are several" do
      other = create(:account, user: user, name: "Cabin")
      other.update_columns(updated_at: 1.year.ago)
      account.touch
      get "/launch/search", params: { search: "cables" }
      expect(response).to redirect_to(account_search_url(account, search: "cables"))
    end

    it "is reached without knowing the account" do
      get "/launch/search", params: { search: "cables" }
      expect(response).to redirect_to(account_search_url(account, search: "cables"))
    end
  end

  it "turns away people who aren't signed in" do
    ask "cables"
    expect(response).to have_http_status(:unauthorized)
  end

  it "turns away people from other accounts" do
    sign_in create(:user)
    ask "cables"
    expect(response).to have_http_status(:forbidden)
  end
end
