require "rails_helper"

RSpec.describe AccountTemplate do
  let(:account) { template.account }

  before { template.user = create(:user) }

  describe AccountTemplate::Home do
    let(:template) { described_class.new(name: "Home", bedrooms: "2", kitchen: "1", garage: "1", family_room: "1", basement: "1") }

    it "adds the rooms" do
      template.save
      expect(account.items.roots.pluck(:name)).to contain_exactly("Master bedroom", "Bedroom 1", "Kitchen", "Garage", "Family room", "Basement")
    end

    it "nests containers in rooms" do
      template.save
      expect(account.items.find_by(name: "Top shelf").ancestors.pluck(:name)).to eq([ "Shelf", "Garage" ])
    end
  end

  describe AccountTemplate::Office do
    let(:template) { described_class.new(name: "Office", office_supply_closet: "1", break_room_pantry: "1", storage_room: "0") }

    it "adds the rooms" do
      template.save
      expect(account.items.pluck(:name)).to contain_exactly("Office supply closet", "Break room snacks")
    end
  end

  describe AccountTemplate::Blank do
    let(:template) { described_class.new(name: "") }

    it "needs a name" do
      expect(template.save).to be(false)
    end
  end
end
