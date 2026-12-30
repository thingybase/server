require "rails_helper"

RSpec.describe "Apple app site association", type: :request do
  let(:links) { response.parsed_body.dig("applinks", "details", 0) }

  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("APPLE_APP_IDS", "").and_return("TEAM123.com.thingybase.Thingybase")
    get "/.well-known/apple-app-site-association"
  end

  it "is there for people who aren't signed in" do
    expect(response).to have_http_status(:ok)
  end

  it "is JSON" do
    expect(response.media_type).to eq("application/json")
  end

  it "names the app" do
    expect(links["appIDs"]).to eq([ "TEAM123.com.thingybase.Thingybase" ])
  end

  it "opens labels in the app" do
    expect(links["components"]).to include({ "/" => "/labels/*" })
  end

  it "opens sign-in links in the app" do
    expect(links["components"]).to include({ "/" => "/email_authentications/*" })
  end
end
