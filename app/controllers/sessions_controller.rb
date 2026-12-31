class SessionsController < ApplicationController
  layout false

  include Superview::Actions

  skip_before_action :authenticate_user, only: :new
  skip_after_action :verify_authorized

  before_action :set_authentication, only: :new

  class OAuthLoginButton < Components::Base
    include Phlex::Rails::Helpers::FormAuthenticityToken

    def initialize(url:, label:, icon:)
      @url = url
      @label = label
      @icon = icon
    end

    def view_template
      form action: @url, method: "post", "data-turbo": "false" do
        input(
          name: "authenticity_token",
          type: "hidden",
          value: form_authenticity_token
        )

        button(class: "btn btn-lg w-full gap-2") do
          render Components::BrandIcon.new(@icon, class: "size-5")
          plain @label
        end
      end
    end
  end

  class New < Views::Confirmation
    include Phlex::Rails::Helpers::Flash

    # How Google signs somebody in here: its `:form`, a `:handoff` from the system's
    # browser in the native apps, or nil in an app too old to do that.
    attr_accessor :authentication, :google

    def cancel_url = root_path
    def page_title = "Sign in to Thingybase"

    def view_template
      render Components::ConfirmationCard.new do |c|
        c.header(
          title: "Continue to your account",
          subtitle: (@google ? "Sign in with your email address or your Google account" : "Sign in with your email address")
        )

        div(class: "alert alert-error", role: "alert") { flash[:alert] } if flash[:alert]

        render Components::Form.new(@authentication, action: email_authentications_path) do |form|
          div(class: "flex flex-col gap-3") do
            render form.field(:email).input(
              type: :email,
              placeholder: "Email address",
              aria_label: "Email address",
              autocomplete: "email",
              autofocus: true,
              class: "input input-lg w-full"
            )
            form.submit("Continue with email", class: "btn btn-primary btn-lg w-full")
          end
        end

        google_template if @google
      end
    end

    def google_template
      div(class: "divider my-0 text-sm text-base-content/50") { "or" }

      if @google == :handoff
        # The app opens this in the system's sign-in sheet instead of loading it.
        a(href: new_session_handoff_path, class: "btn btn-lg w-full gap-2") do
          render Components::BrandIcon.new(:google, class: "size-5")
          plain "Continue with Google"
        end
      else
        render OAuthLoginButton.new(url: google_authorization_path, label: "Continue with Google", icon: :google)
      end
    end
  end

  # The first build of the native apps that opens the system's sign-in sheet.
  HANDOFF_BUILD = 2026_12_30_1730

  def new
    @google = if !shell_app? then :form
    elsif shell_at_least?(HANDOFF_BUILD) then :handoff
    end
    render phlex
  end

  def destroy
    reset_session
    redirect_to root_url
  end

  private
    def set_authentication
      @authentication = NoPassword::Email::Authentication.new(session)
    end
end
