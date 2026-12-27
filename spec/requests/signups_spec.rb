require "rails_helper"

RSpec.describe "Signups", type: :request do
  # Signs in with an email address that doesn't have an account, through the real flow.
  def verify_email(email)
    post email_authentications_path, params: { nopassword_email_authentication: { email: email } }
    url = enqueued_jobs.last.dig("arguments", 3, "params", "url")
    get url
    form = Nokogiri::HTML5(response.body).at_css("form")
    patch form["action"], params: form.css("input[name]").to_h { [ it["name"], it["value"] ] }
  end

  before { ActiveJob::Base.queue_adapter = :test }

  include ActiveJob::TestHelper

  it "sends people who haven't verified their email to do that first" do
    get new_signup_path
    expect(response).to redirect_to(new_email_authentication_path)
  end

  describe "after verifying an email" do
    before { verify_email "new@example.com" }

    it "asks for a name" do
      follow_redirect!
      expect(response.body).to include("Welcome!")
    end

    it "creates the user with the verified email" do
      post signup_path, params: { user: { name: "Kai", email: "somebody-else@example.com" } }
      expect(User.last).to have_attributes(name: "Kai", email: "new@example.com")
    end

    it "signs them in" do
      post signup_path, params: { user: { name: "Kai" } }
      get user_path(User.last)
      expect(response).to have_http_status(:ok)
    end

    it "says why it didn't work" do
      post signup_path, params: { user: { name: "" } }
      expect(response.body).to include("Can&#39;t be blank")
    end
  end
end
