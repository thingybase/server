require "rails_helper"

RSpec.describe "Hosts", type: :request do
  it "sends the bare domain to www" do
    host! "thingybase.com"
    get "/items/abc?search=lamp"
    expect(response).to redirect_to("http://www.thingybase.com/items/abc?search=lamp")
  end

  it "sends the bare domain's homepage to www" do
    host! "thingybase.com"
    get "/"
    expect(response).to redirect_to("http://www.thingybase.com/")
  end

  it "doesn't redirect www" do
    host! "www.thingybase.com"
    get "/"
    expect(response).to have_http_status(:ok)
  end
end
