require "rails_helper"

# How the native apps sign in with Google: in the system's browser, then a pass that
# starts a session in the app.
RSpec.describe "Session handoffs", type: :request do
  let(:user) { create(:user) }
  let(:shell) { { "User-Agent" => "Mozilla/5.0 (iPhone; CPU iPhone OS 27_0 like Mac OS X) Mobile/15E148 ThingybaseShell/202612301730" } }
  let(:pass) { Sessions::HandoffsController.pass_for(user) }

  describe "GET /session/handoff/new, in the system's browser" do
    it "offers Google to somebody who isn't signed in" do
      get new_session_handoff_path
      expect(response.body).to include("Continue with Google")
    end

    it "comes back after signing in" do
      get new_session_handoff_path
      expect(session[:access_denied_url]).to eq(new_session_handoff_url)
    end

    it "hands the app a pass once somebody is signed in" do
      sign_in user
      get new_session_handoff_path
      expect(response.location).to start_with("thingybase://handoff?pass=")
    end

    it "hands over a pass for the person who signed in" do
      sign_in user
      get new_session_handoff_path
      given = Rack::Utils.parse_query(URI(response.location).query).fetch("pass")
      expect(Sessions::HandoffsController.user_for(given)).to eq(user)
    end
  end

  describe "GET /session/handoff, in the app" do
    it "signs the app in" do
      get session_handoff_path(pass:), headers: shell
      expect(session[:user_id]).to eq(user.id)
    end

    it "goes on to the account" do
      get session_handoff_path(pass:), headers: shell
      expect(response).to redirect_to(launch_url)
    end

    it "turns away a pass that has expired" do
      pass
      travel_to 2.minutes.from_now do
        get session_handoff_path(pass:), headers: shell
        expect(session[:user_id]).to be_nil
      end
    end

    it "turns away a pass that was made up" do
      get session_handoff_path(pass: "nonsense"), headers: shell
      expect(response).to redirect_to(new_session_url)
    end

    it "turns away a pass made for something else" do
      other = Rails.application.message_verifier("sessions/handoff").generate(user.id, purpose: :other)
      get session_handoff_path(pass: other), headers: shell
      expect(session[:user_id]).to be_nil
    end

    it "only signs in the app, so a link can't sign a browser in as somebody else" do
      get session_handoff_path(pass:)
      expect(session[:user_id]).to be_nil
    end
  end
end
