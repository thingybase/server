require "rails_helper"

RSpec.describe "Item tools", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:garage) { create(:item, account: account, user: user, container: true, name: "Garage") }
  let(:lamp) { create(:item, account: account, user: user, name: "Lamp") }
  let(:theirs) { create(:item, name: "Their safe", container: true) }

  before { sign_in user }

  def page = Nokogiri::HTML5(response.body)

  describe "changing an icon" do
    it "changes it" do
      patch item_icon_path(lamp), params: { item: { icon_key: "tag" } }
      expect(lamp.reload.icon).to eq("tag")
    end

    it "keeps who added the item" do
      theirs_here = create(:item, account: account, user: account.add_user(create(:user)))
      expect { patch item_icon_path(theirs_here), params: { item: { icon_key: "tag" } } }
        .not_to change { theirs_here.reload.user }
    end

    it "selects the current icon" do
      lamp.update!(icon: "tag")
      get edit_item_icon_path(lamp)
      expect(page.at_css("input[type=radio][checked]")["value"]).to eq("tag")
    end

    it "won't use an icon that doesn't exist" do
      patch item_icon_path(lamp), params: { item: { icon_key: "nope" } }
      expect(page.css("[role=alert]").text).to eq("Does not exist")
    end

    it "is forbidden in another account" do
      patch item_icon_path(theirs), params: { item: { icon_key: "tag" } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "copying an item" do
    it "goes to the copy" do
      post item_copies_path(lamp), params: { item_copy: { number_of_copies: "1" } }
      expect(response).to redirect_to(item_path(Item.last))
    end

    it "makes lots of copies" do
      lamp
      expect { post item_copies_path(lamp), params: { item_copy: { number_of_copies: "3" } } }.to change(Item, :count).by(3)
    end

    it "goes to the container when there's lots of copies" do
      lamp.update!(parent: garage)
      post item_copies_path(lamp), params: { item_copy: { number_of_copies: "2" } }
      expect(response).to redirect_to(item_path(garage))
    end

    it "shows the form again when it's invalid" do
      post item_copies_path(lamp), params: { item_copy: { number_of_copies: "0" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden in another account" do
      theirs
      expect { post item_copies_path(theirs), params: { item_copy: { number_of_copies: "1" } } }.not_to change(Item, :count)
    end
  end

  describe "selecting an account's items" do
    before { [ lamp, garage ] }

    it "deletes the selected items" do
      post account_items_batches_path(account), params: { batch: { action: "delete", uids: [ lamp.uid ] } }
      expect(account.items).to eq([ garage ])
    end

    it "asks before deleting" do
      get new_account_items_batch_path(account)
      expect(page.at_css("button[value=delete]")["data-turbo-confirm"]).to be_present
    end

    it "prints labels for the selected items" do
      post account_items_batches_path(account), params: { batch: { action: "label", uids: [ lamp.uid, garage.uid ] } }
      follow_redirect!
      expect(response.media_type).to eq("application/pdf")
    end

    it "prints a label for one item" do
      post account_items_batches_path(account), params: { batch: { action: "label", uids: [ lamp.uid ] } }
      2.times { follow_redirect! }
      expect(response.media_type).to eq("application/pdf")
    end

    it "says when nothing is selected" do
      post account_items_batches_path(account), params: { batch: { action: "delete" } }
      expect(page.css("[role=alert]").text).to eq("No items are selected")
    end

    it "only does what it knows how to" do
      post account_items_batches_path(account), params: { batch: { action: "destroy", uids: [ lamp.uid ] } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "won't delete items in another account" do
      theirs
      expect { post account_items_batches_path(account), params: { batch: { action: "delete", uids: [ theirs.uid ] } } }
        .not_to change(Item, :count)
    end

    it "is forbidden in another account" do
      post account_items_batches_path(theirs.account), params: { batch: { action: "delete", uids: [ theirs.uid ] } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "selecting a container's items" do
    before { lamp.update!(parent: garage) }

    it "deletes the selected items" do
      post item_batches_path(garage), params: { batch: { action: "delete", uids: [ lamp.uid ] } }
      expect(Item.where(parent: garage)).to be_empty
    end

    it "won't delete items that are somewhere else" do
      elsewhere = create(:item, account: account, user: user)
      expect { post item_batches_path(garage), params: { batch: { action: "delete", uids: [ elsewhere.uid ] } } }
        .not_to change(Item, :count)
    end

    it "is forbidden in another account" do
      get new_item_batch_path(theirs)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "adding an item from a template" do
    it "adds a container to a container" do
      post item_templates_container_path(garage), params: { item: { name: "Shelf", icon_key: "book-shelf" } }
      expect(garage.children.pluck(:name, :container)).to eq([ [ "Shelf", true ] ])
    end

    it "adds a room to an account" do
      post account_items_templates_rooms_path(account), params: { item: { name: "Kitchen", icon_key: "room" } }
      expect(account.items.roots.pluck(:name, :container)).to eq([ [ "Kitchen", true ] ])
    end

    it "suggests an expiration for perishables" do
      get new_account_items_templates_perishable_path(account)
      expect(page.at_css("input[name='item[expires_at]']")["value"]).to be_present
    end

    it "adds a perishable that expires" do
      post account_items_templates_perishables_path(account), params: { item: { name: "Milk", icon_key: "tag", expires_at: "next week" } }
      expect(account.items.last.expires_at).to be_future
    end

    it "says why an item couldn't be added" do
      post account_items_templates_items_path(account), params: { item: { name: "", icon_key: "object" } }
      expect(page.css("[role=alert]").text).to eq("Can't be blank")
    end

    it "is forbidden in another account" do
      expect { post account_items_templates_items_path(theirs.account), params: { item: { name: "Lamp" } } }
        .not_to change { theirs.account.items.count }
    end

    it "is forbidden in another account's container" do
      post item_templates_item_path(theirs), params: { item: { name: "Lamp" } }
      expect(response).to have_http_status(:forbidden)
    end
  end
end
