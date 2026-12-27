require "rails_helper"

RSpec.describe "Google sign in", type: :request do
  let(:user) { create(:user) }

  describe "POST /google_authorization" do
    # Forgery protection is off in the test environment, which would hide a sign-in
    # button that doesn't send a valid token.
    around do |example|
      original = ActionController::Base.allow_forgery_protection
      ActionController::Base.allow_forgery_protection = true
      example.run
    ensure
      ActionController::Base.allow_forgery_protection = original
    end

    let(:token) do
      get new_session_path
      Nokogiri::HTML5(response.body)
        .at_css("form[action='#{google_authorization_path}'] input[name='authenticity_token']")["value"]
    end

    it "sends people to Google from the sign-in page button" do
      post google_authorization_path, params: { authenticity_token: token }
      expect(response.location).to start_with("https://accounts.google.com/")
    end

    it "uses the callback address registered with Google" do
      post google_authorization_path, params: { authenticity_token: token }
      expect(response.location).to include(CGI.escape("http://www.example.com/auth/google_oauth2/callback"))
    end

    it "rejects requests without a valid token" do
      post google_authorization_path, params: { authenticity_token: "forged" }
      expect(response).to redirect_to(new_session_url)
    end
  end

  describe "GET /auth/google_oauth2/callback" do
    it "signs in an existing user" do
      sign_in user
      get user_path(user)
      expect(response).to have_http_status(:ok)
    end

    it "creates an account for a new email address" do
      expect { sign_in_with_google email: "new@example.com", name: "New Person" }
        .to change { User.where(email: "new@example.com", name: "New Person").count }.by(1)
    end

    it "returns people to the page they were denied" do
      get accounts_path
      sign_in user
      expect(response).to redirect_to(accounts_url)
    end

    it "refuses an email address Google hasn't verified" do
      sign_in_with_google email: user.email, name: user.name, email_verified: false
      expect(response).to redirect_to(new_session_url)
    end

    it "refuses a state token from another session" do
      stub_google "email" => user.email, "email_verified" => true
      get google_authorization_callback_path, params: { code: "code", state: "forged" }
      expect(response).to redirect_to(new_session_url)
    end

    it "doesn't sign in after a forged callback" do
      stub_google "email" => user.email, "email_verified" => true
      get google_authorization_callback_path, params: { code: "code", state: "forged" }
      get user_path(user)
      expect(response).to have_http_status(:unauthorized)
    end

    it "tells people when they cancel at Google" do
      get google_authorization_callback_path, params: { error: "access_denied", state: google_state_token }
      follow_redirect!
      expect(response.body).to include("Try signing in again")
    end
  end
end
