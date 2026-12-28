module Accounts
  # Upgrades an account through Stripe Checkout, which sends people back to `show`.
  class PaymentsController < BaseController
    include NoCheckout::Stripe::CheckoutSession

    # `new` explains the upgrade, and `create` starts the checkout.
    skip_before_action :assign_created_checkout_session

    before_action :require_checkout_for_account, only: :show

    class View < Views::Base
      FEATURES = [
        "Add up to 6 family members to find stuff and stay organized",
        "Keep track of an unlimited number of items",
        "Waste less by tracking expiration dates on items",
        "Print magic labels that you can scan with your phone"
      ].freeze

      attr_accessor :account

      def around_template
        render Views::Layouts::Base.new(title:) do
          section(class: "hero-lg") do
            div(class: "flex flex-col gap-8") do
              render Components::Notices.new
              render Components::PageTitle.new(title:, subtitle:)
              super
            end
            render Components::Vector.new(key: "illustrations/save-earth.svg")
          end
        end
      end

      def features_template
        ul { FEATURES.each { |feature| li { feature } } }
      end
    end

    class New < View
      include Phlex::Rails::Helpers::FormAuthenticityToken

      def title = "Get Thingybase Home Plus"
      def subtitle = "$4.99 per month billed annually"

      def view_template
        # Turbo can't follow the redirect to Stripe.
        form(action: account_payment_path(@account), method: :post, data_turbo: "false", class: "flex flex-col gap-4") do
          input(type: :hidden, name: "authenticity_token", value: form_authenticity_token)
          button(type: "submit", class: "btn btn-primary btn-lg w-full") { "Upgrade now →" }
          p { "Stripe will process your payment information and complete the upgrade." }
        end

        div(class: "prose") do
          p { "Get these superpowers in just a few minutes:" }
          features_template
        end
      end
    end

    class Show < View
      def title = "Thank you, thank you, thank you!"
      def subtitle = "You successfully upgraded to Thingybase Home Plus"

      def view_template
        div(class: "prose") do
          p { "Start using all these goodies:" }
          features_template
        end

        div { show(@account, class: "btn btn-primary") { "Start using these new features →" } }
      end
    end

    def new
      render component
    end

    def create
      @checkout_session = create_checkout_session
      redirect_to @checkout_session.url, status: :see_other, allow_other_host: true
    end

    def show
      unless @checkout_session&.subscription
        return redirect_to new_account_payment_url(@account), alert: "Payment was not completed"
      end

      subscription = Stripe::Subscription.retrieve(@checkout_session.subscription)
      @account.subscribe_from_stripe! subscription, user: current_user, plan: HomePlan
      render component
    end

    private
      # Otherwise one payment could upgrade every account somebody has.
      def require_checkout_for_account
        raise ActiveRecord::RecordNotFound unless @checkout_session.metadata[:account_id] == @account.id.to_s
      end

      def stripe_customer
        @stripe_customer ||= find_or_create_stripe_customer
      end

      def find_or_create_stripe_customer
        begin
          Stripe::Customer.retrieve(stripe_customer_id)
        # Blurg ... wish Stripe just returned a response object that's not an exception.
        rescue Stripe::InvalidRequestError => e
          case e.response.data
            in error: { code: "resource_missing" }
              Stripe::Customer.create(
                id: stripe_customer_id,
                name: current_user.name,
                email: current_user.email)
            else
              raise
          end
        end
      end

      def create_checkout_session
        super(
          customer: stripe_customer,
          mode: "subscription",
          payment_method_types: ["card"],
          line_items: [{
            price: stripe_price,
            quantity: 1
          }],
          metadata: {
            account_id: @account.id,
            user_id: current_user.id
          })
      end

      def stripe_price
        ENV.fetch("STRIPE_ACCOUNT_PRICE")
      end

      def stripe_customer_id
        raise "nil user.id" if current_user.id.nil?

        current_user.id.to_s
      end
  end
end
