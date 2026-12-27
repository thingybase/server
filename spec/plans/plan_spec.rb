require "rails_helper"

RSpec.describe ApplicationPlan do
  let(:account) { create(:account) }

  describe FreePlan do
    subject(:plan) { described_class.new(account:) }

    it "limits items" do
      expect(plan.items.maximum).to eq 100
    end

    it "disables custom fields" do
      expect(plan.custom_fields).to be_disabled
    end

    it "upgrades to the home plan" do
      expect(plan.upgrade).to be_a HomePlan
    end
  end

  describe HomePlan do
    subject(:plan) { described_class.new(account:) }

    it "has unlimited items" do
      expect(plan.items.maximum).to be_infinite
    end

    it "enables custom fields" do
      expect(plan.custom_fields).to be_enabled
    end

    it "has no upgrade" do
      expect(plan.upgrade).to be_nil
    end
  end
end
