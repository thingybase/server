# OmniAuth looks for its CSRF token in `session[:csrf]` by default, but Rails keeps it
# in `session[:_csrf_token]`. Without this every sign-in button fails with an
# `authenticity_error`.
OmniAuth.config.request_validation_phase = OmniAuth::AuthenticityTokenProtection.new(key: :_csrf_token)

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :developer unless Rails.env.production?
  provider :google_oauth2, ENV['GOOGLE_CLIENT_ID'], ENV['GOOGLE_CLIENT_SECRET']
end
