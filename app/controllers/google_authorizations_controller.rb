# Signs people in with their Google account.
class GoogleAuthorizationsController < NoPassword::OAuth::GoogleAuthorizationsController
  skip_security!

  # Canceling at Google or returning with a stale link lands here without the params
  # we need, or with a state token that doesn't match the session.
  rescue_from KeyError, HTTP::Error, ActionController::InvalidAuthenticityToken do |error|
    logger.warn "Google sign in failed: #{error.class}"
    authorization_failed
  end

  def self.client_id = ENV["GOOGLE_CLIENT_ID"]
  def self.client_secret = ENV["GOOGLE_CLIENT_SECRET"]

  protected
    def authorization_succeeded(user_info)
      # Accounts are matched by email, so an address Google hasn't verified can't be trusted.
      return authorization_failed unless user_info["email_verified"].to_s == "true"

      user = User.find_or_create_by!(email: user_info.fetch("email")) do |new_user|
        new_user.name = user_info.fetch("name")
      end

      redirect_url = access_denied_url || launch_url
      reset_session # Prevents session fixation attacks
      self.current_user = user
      redirect_to redirect_url
    end

    def authorization_failed
      redirect_to new_session_url, alert: "That didn't work. Try signing in again."
    end

    # This is the address registered in Google's console.
    def callback_url = google_authorization_callback_url
end
