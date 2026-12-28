require "rails_helper"

RSpec.describe "Item limits", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:garage) { create(:item, account: account, user: user, container: true, name: "Garage") }
  let(:lamp) { create(:item, account: account, user: user, name: "Lamp") }
  let(:move) { create(:move, account: account, user: user) }

  before do
    sign_in user
    [ garage, lamp, move ]
  end

  # Adds items until the account has this many.
  def fill(total)
    Item.insert_all! Array.new(total - account.items.count) {
      { name: "Item #{it}", account_id: account.id, user_id: user.id, container: false, uuid: SecureRandom.uuid }
    }
  end

  def add_item = post(account_items_path(account), params: { item: { name: "Lantern" } })

  describe "a free account with room for one more" do
    before { fill 99 }

    it "adds the last item" do
      expect { add_item }.to change(account.items, :count).by(1)
    end

    it "says the last item was added" do
      add_item
      follow_redirect!
      expect(response.body).to include("Lantern created")
    end

    it "won't make more copies than there's room for" do
      expect { post item_copies_path(lamp), params: { item_copy: { number_of_copies: "2" } } }.not_to change(Item, :count)
    end

    it "says how many copies there's room for" do
      post item_copies_path(lamp), params: { item_copy: { number_of_copies: "2" } }
      expect(Nokogiri::HTML5(response.body).css("[role=alert]").text).to eq("Can't be more than 1, because your plan is limited to 100 items")
    end

    it "makes copies there's room for" do
      expect { post item_copies_path(lamp), params: { item_copy: { number_of_copies: "1" } } }.to change(Item, :count).by(1)
    end
  end

  describe "a full free account" do
    before { fill 100 }

    {
      "items" => -> { add_item },
      "items to a container" => -> { post item_children_path(garage), params: { item: { name: "Lantern" } } },
      "items from an account template" => -> { post account_items_templates_rooms_path(account), params: { item: { name: "Kitchen" } } },
      "items from a container template" => -> { post item_templates_item_path(garage), params: { item: { name: "Lantern" } } },
      "copies" => -> { post item_copies_path(lamp), params: { item_copy: { number_of_copies: "1" } } },
      "moving labels for new items" => -> { post move_movement_builder_path(move), params: { movement_builder: { name: "Box", destination_id: garage.id } } }
    }.each do |things, request|
      it "won't add #{things}" do
        expect { instance_exec(&request) }.not_to change(Item, :count)
      end

      it "offers to upgrade instead of adding #{things}" do
        instance_exec(&request)
        expect(response.body).to include("Upgrade now", new_account_payment_path(account))
      end
    end

    it "explains the limit before people fill in the form" do
      get new_account_item_path(account)
      expect(response).to have_http_status(:forbidden)
    end

    it "still offers moving labels for items it already has" do
      get new_move_movement_builder_path(move)
      expect(response.body).to include(new_move_movement_path(move))
    end

    it "still shows items" do
      get item_path(lamp)
      expect(response.body).to include("Lamp")
    end

    it "still changes items" do
      patch item_path(lamp), params: { item: { name: "Lamp", parent_id: garage.id } }
      expect(lamp.reload.parent).to eq(garage)
    end

    it "adds items again after deleting one" do
      delete item_path(lamp)
      expect { add_item }.to change(account.items, :count).by(1)
    end

    it "is still forbidden to other people" do
      sign_in create(:user)
      get new_account_item_path(account)
      expect(response.body).not_to include("Upgrade now")
    end
  end

  describe "a full account on the home plan" do
    before do
      fill 100
      create(:subscription, account: account, user: user, plan: HomePlan)
    end

    it "adds items" do
      expect { add_item }.to change(account.items, :count).by(1)
    end

    it "makes copies" do
      expect { post item_copies_path(lamp), params: { item_copy: { number_of_copies: "2" } } }.to change(Item, :count).by(2)
    end
  end
end
