require 'rails_helper'

RSpec.describe Item, type: :model do
  subject { build(:item) }
  it { is_expected.to validate_presence_of(:name) }

  describe "#icon_key" do
    it { is_expected.to allow_value(nil).for(:icon_key) }
    it { is_expected.to allow_value("folder").for(:icon_key) }
    it { is_expected.to_not allow_value("no-asdlkjasdlkj_exists").for(:icon_key) }
  end

  describe "#icon" do
    context "container=false" do
      it "defaults to 'object'" do
        expect(subject.icon).to eql "object"
      end
    end
    context "container=true" do
      subject { build(:item, container: true) }
      it "defaults to 'folder'" do
        expect(subject.icon).to eql "folder"
      end
    end
    context "icon_key='home'" do
      subject { build(:item, icon_key: "home") }
      it "is 'folder'" do
        expect(subject.icon).to eql "home"
      end
    end
  end

  describe "#container" do
    context "true" do
      subject { build(:item, container: true) }
      it "#children#<< does not raise error" do
        expect{subject.children << build(:item)}.to_not raise_error
      end
      it "#add_child does not raise error" do
        expect{subject.add_child build(:item)}.to_not raise_error
      end
      context "changing to false" do
        subject { build(:item, container: true) }
        context "with children" do
          before do
            subject.children << build(:item)
            subject.container = false
          end
          it { is_expected.to_not be_valid }
        end
        context "without children" do
          before do
            subject.container = false
          end
          it { is_expected.to be_valid }
        end
      end
    end
    context "false" do
      subject { build(:item, container: false) }
      it "#children#<< raises error" do
        expect{subject.children << build(:item)}.to raise_error(Item::ReadonlyAssociationDelegate::AppendError)
      end
      it "#add_child raises error" do
        expect{subject.add_child build(:item)}.to raise_error(Item::ReadonlyAssociationDelegate::AppendError)
      end
    end
  end

  describe "#parent" do
    let(:root) { build(:item) }
    context "root" do
      subject { root }
      it { is_expected.to be_root }
      it { is_expected.to be_valid }
    end
    describe "validate parent" do
      let(:root) { build(:item, container: parent_is_container) }
      let(:child) { build(:item, parent: root)  }
      subject { child }
      context "is container" do
        let(:parent_is_container) { true }
        it { is_expected.to_not be_root }
        it { is_expected.to be_valid }
      end
      context "is not container" do
        let(:parent_is_container) { false }
        it { is_expected.to_not be_root }
        it { is_expected.to_not be_valid }
      end
    end
  end

  describe "#ancestors" do
    let(:account) { create(:account) }
    let(:garage) { create(:item, name: "Garage", container: true, account: account) }
    let(:shelf) { create(:item, name: "Shelf", container: true, account: account) }
    let!(:hammer) { create(:item, name: "Hammer", account: account, parent: shelf) }

    it "follows a container that's moved" do
      shelf.update!(parent: garage)
      expect(hammer.reload.ancestors.map(&:name)).to eq([ "Shelf", "Garage" ])
    end
  end

  describe "#search_by_name" do
    let!(:hood) { create(:item, name: "Hood - 48-58mm") }
    let!(:nikon) { create(:item, name: "Nikon HB-35 lens hood") }
    let!(:ew) { create(:item, name: "EW-63C lens hood") }
    let!(:hook) { create(:item, name: "Ook Hooks") }
    let(:results) { Item.search_by_name(term) }
    subject { results }

    context "hoo" do
      let(:term) { "hoo" }
      it { is_expected.to include(hood, nikon, ew, hook) }
    end

    context "hook" do
      let(:term) { "hook" }
      it { is_expected.to include(hook) }
      it { is_expected.to_not include(hood, nikon, ew) }
    end

    context "said out loud, without the punctuation or in another order" do
      let(:term) { "hoods nikon hb35" }
      it { is_expected.to contain_exactly(nikon) }
    end

    context "hood" do
      let(:term) { "hood" }
      it { is_expected.to include(hood, nikon, ew) }
      it { is_expected.to_not include(hook) }
    end

    # A plural finds the singular: people ask for "hoods" when the label says "hood".
    context "hoods" do
      let(:term) { "hoods" }
      it { is_expected.to include(hood, nikon, ew) }
      it { is_expected.to_not include(hook) }
    end

    context "plurals that aren't just an s" do
      let!(:box) { create(:item, name: "Box of cables") }
      let!(:battery) { create(:item, name: "AA Battery") }

      context "boxes" do
        let(:term) { "boxes" }
        it { is_expected.to include(box) }
      end

      context "batteries" do
        let(:term) { "batteries" }
        it { is_expected.to include(battery) }
      end
    end

    context "names with accents" do
      let!(:creme) { create(:item, name: "Crème brûlée torch") }
      let(:term) { "crème" }
      it { is_expected.to include(creme) }
    end
  end

  describe "expiring" do
    subject { build(:item, expires_at:) }

    context "earlier today" do
      let(:expires_at) { Time.current.beginning_of_day }
      it { is_expected.to_not be_expired }
      it { is_expected.to be_expiring_soon }
    end

    context "yesterday" do
      let(:expires_at) { 1.day.ago }
      it { is_expected.to be_expired }
    end

    context "next year" do
      let(:expires_at) { 1.year.from_now }
      it { is_expected.to_not be_expiring_soon }
    end

    context "never" do
      let(:expires_at) { nil }
      it { is_expected.to_not be_expired }
    end
  end

  describe "#contents" do
    subject { build(:item, container: true, items_count:, containers_count:).contents }
    let(:items_count) { 0 }
    let(:containers_count) { 0 }

    it { is_expected.to eq "Empty" }

    context "with things inside" do
      let(:items_count) { 3 }
      let(:containers_count) { 1 }
      it { is_expected.to eq "3 items, 1 container" }
    end
  end
end
