require "rails_helper"

RSpec.describe "Error pages", type: :request do
  let(:item) { create(:item) }

  it "asks people to log in" do
    get item_path(item)
    expect(response.body).to include("This content is protected")
  end

  it "says who people are signed in as when they can't see something" do
    user = create(:user, name: "Ash")
    sign_in user
    get item_path(item)
    expect(response.body).to include("Ash", user.email)
  end

  it "says when something isn't there" do
    sign_in create(:user)
    get "/items/abc"
    expect(response.body).to include("Not found")
  end

  it "shows link previews of protected content without what's in it" do
    get account_path(item.account, format: :opengraph)
    expect(response.body).to include("Log in to view this protected content")
  end
end
