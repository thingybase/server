# Tells iPhones, iPads and Macs which links open in the Thingybase app instead of a browser:
# the QR code on a label, read by the Camera app, goes straight to the item in the app, and
# the link in a sign-in email finishes signing in where it was started.
# Apple fetches this from /.well-known/apple-app-site-association.
#
# `APPLE_APP_IDS` names the apps, as `<team id>.<bundle id>` with commas between them.
class AppleAppSiteAssociationsController < ApplicationController
  skip_security!

  LINKS = %w[/labels/* /email_authentications/*].freeze

  def show
    render json: { applinks: { details: [ { appIDs: apps, components: LINKS.map { { "/": it } } } ] } }
  end

  private
    def apps = ENV.fetch("APPLE_APP_IDS", "").split(",").map(&:strip)
end
