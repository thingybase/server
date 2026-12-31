module Sessions
  # Carries a sign-in from the system's browser into the native apps. Google won't sign
  # anybody in inside an app's own web view, so the app opens `new` in the sign-in sheet
  # the system gives it. Once somebody is signed in there, `new` hands the app a pass
  # that's good for a minute, and the app opens `show` with it to start a session of its own.
  class HandoffsController < ApplicationController
    include Superview::Actions

    # The address only the app that opened the sign-in sheet is given.
    APP = "thingybase://handoff"
    GOOD_FOR = 1.minute

    skip_security!
    layout false

    class New < Views::Confirmation
      def cancel_url = new_session_path
      def page_title = "Sign in to Thingybase"

      def view_template
        render Components::ConfirmationCard.new do |c|
          c.header(title: "Continue to your account", subtitle: "Sign in with your Google account")
          render SessionsController::OAuthLoginButton.new(url: google_authorization_path, label: "Continue with Google", icon: :google)
        end
      end
    end

    def new
      if current_user
        redirect_to "#{APP}?#{{ pass: self.class.pass_for(current_user) }.to_query}", allow_other_host: true
      else
        # Signing in comes back here, and then on to the app.
        session[:access_denied_url] = request.url
        render component(New)
      end
    end

    def show
      if user = (self.class.user_for(params[:pass]) if shell_app?)
        reset_session # Prevents session fixation attacks
        self.current_user = user
        redirect_to launch_url
      else
        redirect_to new_session_url, alert: "That didn't work. Try signing in again."
      end
    end

    def self.pass_for(user) = verifier.generate(user.id, purpose: :handoff, expires_in: GOOD_FOR)
    def self.user_for(pass) = User.find_by(id: verifier.verified(pass.to_s, purpose: :handoff))
    def self.verifier = Rails.application.message_verifier("sessions/handoff")
  end
end
