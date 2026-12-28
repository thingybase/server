require "rails_helper"

RSpec.describe "Payments", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:expires_at) { 1.year.from_now.change(usec: 0) }

  before { sign_in user }

  describe "GET /accounts/:account_id/payment/new" do
    it "explains the upgrade" do
      get new_account_payment_path(account)
      expect(response.body).to include("Get Thingybase Home Plus")
    end

    it "is forbidden for other accounts" do
      get new_account_payment_path(create(:account))
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /accounts/:account_id/payment" do
    let(:checkout) { instance_double(Stripe::Checkout::Session, url: "https://checkout.stripe.com/pay") }

    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("STRIPE_ACCOUNT_PRICE").and_return("price_1")
      allow(Stripe::Customer).to receive(:retrieve).with(user.id.to_s).and_return(instance_double(Stripe::Customer))
      allow(Stripe::Checkout::Session).to receive(:create).and_return(checkout)
    end

    it "sends people to Stripe" do
      post account_payment_path(account)
      expect(response).to redirect_to("https://checkout.stripe.com/pay")
    end

    it "asks Stripe to return to the account" do
      post account_payment_path(account)
      expect(Stripe::Checkout::Session).to have_received(:create)
        .with(hash_including(success_url: "#{account_payment_url(account)}?id={CHECKOUT_SESSION_ID}", metadata: { account_id: account.id, user_id: user.id }))
    end

    it "is forbidden for other accounts" do
      post account_payment_path(create(:account))
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /accounts/:account_id/payment" do
    def return_from_stripe(subscription:, paid_for: account)
      allow(Stripe::Checkout::Session).to receive(:retrieve).with("cs_1")
        .and_return(Stripe::Checkout::Session.construct_from(id: "cs_1", subscription: subscription, metadata: { account_id: paid_for.id.to_s }))
      allow(Stripe::Subscription).to receive(:retrieve).with("sub_1")
        .and_return(Stripe::Subscription.construct_from(id: "sub_1", current_period_end: expires_at.to_i))
      get account_payment_path(account, id: "cs_1")
    end

    it "thanks people who paid" do
      return_from_stripe subscription: "sub_1"
      expect(response.body).to include("Thank you, thank you, thank you!")
    end

    it "upgrades the account" do
      return_from_stripe subscription: "sub_1"
      expect(account.plan).to be_a(HomePlan)
    end

    it "upgrades until the subscription ends" do
      return_from_stripe subscription: "sub_1"
      expect(account.subscription.expires_at).to eq(expires_at)
    end

    it "records the subscription once when the page is reloaded" do
      2.times { return_from_stripe subscription: "sub_1" }
      expect(account.subscriptions.pluck(:stripe_id)).to eq([ "sub_1" ])
    end

    it "won't upgrade with a payment for another account" do
      return_from_stripe subscription: "sub_1", paid_for: create(:account, user: user)
      expect(account.plan).to be_a(FreePlan)
    end

    it "can't find a payment for another account" do
      return_from_stripe subscription: "sub_1", paid_for: create(:account, user: user)
      expect(response).to have_http_status(:not_found)
    end

    it "doesn't upgrade people who didn't pay" do
      return_from_stripe subscription: nil
      expect(account.plan).to be_a(FreePlan)
    end

    it "tells people who didn't pay" do
      return_from_stripe subscription: nil
      follow_redirect!
      expect(response.body).to include("Payment was not completed")
    end
  end
end
