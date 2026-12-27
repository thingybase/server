require "rails_helper"

RSpec.describe "Moves", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:move) { create(:move, account: account, user: user) }
  let(:garage) { create(:item, account: account, user: user, container: true, name: "Garage") }
  let(:shelf) { create(:item, account: account, user: user, container: true, name: "Shelf", parent: garage) }
  let(:lamp) { create(:item, account: account, user: user, name: "Lamp") }
  let(:movement) { create(:movement, account: account, user: user, move: move, origin: lamp, destination: garage) }
  let(:theirs) { create(:item, name: "Their safe", container: true) }
  let(:their_move) { create(:move) }
  let(:their_movement) { create(:movement) }

  before { sign_in user }

  def page = Nokogiri::HTML5(response.body)

  def member
    account.add_user(create(:user)).tap { sign_in it }
  end

  describe "starting a move" do
    it "starts it" do
      post account_move_path(account)
      expect(response).to redirect_to(move_path(account.reload.move))
    end

    it "goes to the move that's already started" do
      move
      get new_account_move_path(account)
      expect(response).to redirect_to(move_path(move))
    end

    it "is only for the account's owner" do
      member
      expect { post account_move_path(account) }.not_to change(Move, :count)
    end

    it "is forbidden in another account" do
      post account_move_path(theirs.account)
      expect(response).to have_http_status(:forbidden)
    end

    it "asks people to log in" do
      delete session_path
      post account_move_path(account)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /moves/:id" do
    it "lists what's being moved" do
      movement
      get move_path(move)
      expect(response.body).to include("Lamp", "Garage")
    end

    it "asks before deleting the move" do
      get move_path(move)
      expect(page.at_css("a[data-turbo-method=delete][href$='#{move_path(move)}']")["data-turbo-confirm"]).to be_present
    end

    it "doesn't offer to delete it to members who can't" do
      member
      get move_path(move)
      expect(response.body).not_to include("Delete move")
    end

    it "is forbidden in another account" do
      get move_path(their_move)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /moves/:id" do
    it "changes where new items go" do
      patch move_path(move), params: { move: { new_item_container_id: garage.id } }
      expect(move.reload.new_item_container).to eq(garage)
    end

    it "won't put new items in another account's container" do
      patch move_path(move), params: { move: { new_item_container_id: theirs.id } }
      expect(page.css("[role=alert]").text).to eq("Must be in the same account")
    end

    it "is only for the account's owner" do
      member
      patch move_path(move), params: { move: { new_item_container_id: garage.id } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /moves/:id" do
    before { movement }

    it "deletes the move" do
      expect { delete move_path(move) }.to change(Move, :count).by(-1)
    end

    it "keeps the items" do
      expect { delete move_path(move) }.not_to change(Item, :count)
    end

    it "is forbidden in another account" do
      their_move
      expect { delete move_path(their_move) }.not_to change(Move, :count)
    end
  end

  describe "making a moving label for a new item" do
    let(:params) { { movement_builder: { name: "Box of books", destination_id: garage.id } } }

    it "adds the item" do
      post move_movement_builder_path(move), params: params
      expect(account.items.find_by(name: "Box of books").movement.destination).to eq(garage)
    end

    it "puts the item in the move's container" do
      move.update!(new_item_container: shelf)
      post move_movement_builder_path(move), params: params
      expect(account.items.find_by(name: "Box of books").parent).to eq(shelf)
    end

    it "says why it couldn't be made" do
      post move_movement_builder_path(move), params: { movement_builder: { name: "", destination_id: garage.id } }
      expect(page.css("[role=alert]").text).to eq("Can't be blank")
    end

    it "doesn't add the item when the destination is wrong" do
      garage
      theirs
      expect { post move_movement_builder_path(move), params: { movement_builder: { name: "Box", destination_id: theirs.id } } }
        .not_to change(Item, :count)
    end

    it "is forbidden in another account" do
      post move_movement_builder_path(their_move), params: params
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "making a moving label for an existing item" do
    it "makes it" do
      post move_movements_path(move), params: { movement: { origin_id: lamp.id, destination_id: garage.id } }
      expect(response).to redirect_to(movement_path(lamp.reload.movement))
    end

    it "shows the path to each place it could go" do
      shelf
      get new_move_movement_path(move)
      expect(page.css("select[name='movement[destination_id]'] option").map(&:text)).to eq([ "Garage", "Garage / Shelf" ])
    end

    it "won't use another account's items" do
      post move_movements_path(move), params: { movement: { origin_id: theirs.id, destination_id: garage.id } }
      expect(page.css("[role=alert]").text).to eq("Must be in the same account")
    end

    it "won't use another account's containers" do
      expect { post move_movements_path(move), params: { movement: { origin_id: lamp.id, destination_id: theirs.id } } }
        .not_to change(Movement, :count)
    end

    it "is forbidden in another account" do
      post move_movements_path(their_move), params: { movement: { origin_id: lamp.id, destination_id: garage.id } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "moving an item from its page" do
    it "makes a moving label" do
      move
      post item_movement_path(lamp), params: { movement: { destination_id: garage.id } }
      expect(lamp.reload.movement.destination).to eq(garage)
    end

    it "goes to the moving label it already has" do
      movement
      get new_item_movement_path(lamp)
      expect(response).to redirect_to(movement_path(movement))
    end

    it "offers to start a move first" do
      get new_item_movement_path(lamp)
      expect(response).to redirect_to(new_account_move_path(account))
    end

    it "is forbidden in another account" do
      post item_movement_path(theirs), params: { movement: { destination_id: garage.id } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /movements/:id" do
    it "shows the moving label" do
      get movement_path(movement)
      expect(response.body).to include("Lamp", "Garage")
    end

    it "prints the moving label" do
      get movement_path(movement, format: :pdf)
      expect(response.body).to start_with("%PDF")
    end

    it "is where its QR code goes" do
      get movement_scan_path(movement)
      expect(response).to redirect_to(movement_path(movement))
    end

    it "is forbidden in another account" do
      get movement_path(their_movement)
      expect(response).to have_http_status(:forbidden)
    end

    it "won't print another account's moving labels" do
      get movement_path(their_movement, format: :pdf)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /movements/:id" do
    it "changes where the item goes" do
      patch movement_path(movement), params: { movement: { origin_id: lamp.id, destination_id: shelf.id } }
      expect(movement.reload.destination).to eq(shelf)
    end

    it "starts with the item that's being moved" do
      get edit_movement_path(movement)
      expect(page.at_css("select[name='movement[origin_id]'] option[selected]").text).to eq("Lamp")
    end

    it "shows the form again when it's invalid" do
      patch movement_path(movement), params: { movement: { origin_id: lamp.id, destination_id: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden in another account" do
      patch movement_path(their_movement), params: { movement: { destination_id: garage.id } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /movements/:id" do
    it "deletes the moving label" do
      delete movement_path(movement)
      expect(response).to redirect_to(move_path(move))
    end

    it "keeps the item" do
      movement
      expect { delete movement_path(movement) }.not_to change(Item, :count)
    end

    it "is forbidden in another account" do
      their_movement
      expect { delete movement_path(their_movement) }.not_to change(Movement, :count)
    end
  end
end
