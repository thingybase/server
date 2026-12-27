# Signs users in through the real Google callback, with only Google's own API
# stubbed, so request specs exercise the same session code paths as production.
module AuthenticationHelpers
  def sign_in(user)
    sign_in_with_google email: user.email, name: user.name
  end

  def sign_in_with_google(email_verified: true, **user_info)
    stub_google user_info.merge(email_verified: email_verified).stringify_keys
    get google_authorization_callback_path, params: { code: "code", state: google_state_token }
  end

  # Starts a sign in and returns the state token Google would hand back.
  def google_state_token
    post google_authorization_path
    Rack::Utils.parse_query(URI(response.location).query).fetch("state")
  end

  def stub_google(user_info)
    google = NoPassword::OAuth::GoogleAuthorizationsController
    allow(HTTP).to receive(:post).with(google::TOKEN_URL, anything)
      .and_return(instance_double(HTTP::Response, parse: { "access_token" => "token" }))
    allow(HTTP).to receive(:auth).with("Bearer token")
      .and_return(instance_double(HTTP::Client, get: instance_double(HTTP::Response, parse: user_info)))
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
