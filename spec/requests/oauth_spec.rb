require "rails_helper"

RSpec.describe "OAuth sign in", type: :request do
  # The test environment turns forgery protection off, which hides mismatches between
  # the token Rails puts in the form and the one OmniAuth checks. OmniAuth's test mode
  # skips the redirect to Google, so that goes off too.
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    OmniAuth.config.test_mode = false
    OmniAuth.config.before_request_phase { |env| env["omniauth.strategy"].options.client_id = "test-client" }
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
    OmniAuth.config.test_mode = true
    OmniAuth.config.before_request_phase = nil
  end

  def google_form_token
    get new_session_path
    Nokogiri::HTML5(response.body)
      .at_css("form[action='/auth/google_oauth2'] input[name='authenticity_token']")["value"]
  end

  describe "POST /auth/google_oauth2" do
    it "sends people to Google from the sign-in page button" do
      post "/auth/google_oauth2", params: { authenticity_token: google_form_token }
      expect(response.location).to start_with("https://accounts.google.com/")
    end

    it "rejects requests without a valid token" do
      post "/auth/google_oauth2", params: { authenticity_token: "forged" }
      expect(response).to redirect_to(%r{/auth/failure\?message=authenticity_error})
    end
  end

  describe "GET /auth/failure" do
    it "sends people back to the sign-in page" do
      get "/auth/failure", params: { message: "access_denied", strategy: "google_oauth2" }
      expect(response).to redirect_to(new_session_url)
    end

    it "says the sign in didn't work" do
      get "/auth/failure", params: { message: "access_denied", strategy: "google_oauth2" }
      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Try signing in again")
    end
  end
end
