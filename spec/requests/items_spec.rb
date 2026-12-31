require "rails_helper"

RSpec.describe "Items", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:container) { create(:item, account: account, user: user, container: true, name: "Garage") }
  let(:item) { create(:item, account: account, user: user, name: "Beach umbrella") }
  let(:other_item) { create(:item, name: "Theirs", container: true) }

  before { sign_in user }

  describe "GET /items/:id" do
    it "shows an item" do
      get item_path(item)
      expect(response.body).to include("Beach umbrella")
    end

    it "pictures the item's label with a code that scans" do
      get item_path(item)
      expect(Nokogiri::HTML5(response.body).at_css("svg[aria-label='QR code']")).to be_present
    end

    it "prints the label from the item's page" do
      get item_path(item)
      expect(Nokogiri::HTML5(response.body).at_css("a[data-label-tape]")["href"]).to eq(label_standard_path(item.label, format: :pdf))
    end

    it "shows a container and its contents" do
      create(:item, account: account, user: user, parent: container, name: "Camping stove")
      get item_path(container)
      expect(response.body).to include("Camping stove")
    end

    it "renders the page for Turbo visits" do
      get item_path(item), headers: { "Accept" => "text/html, application/xhtml+xml" }
      expect(response.body).to include(edit_item_path(item))
    end

    it "is forbidden in another account" do
      get item_path(other_item)
      expect(response).to have_http_status(:forbidden)
    end

    it "offers to join another account" do
      get item_path(other_item)
      expect(response.body).to include("Request to join account")
    end
  end

  describe "GET /items/:id.opengraph" do
    let!(:child) { create(:item, account: account, user: user, parent: container, name: "Secret stash") }

    before { delete session_path }

    it "shows the name to people who aren't signed in" do
      get item_path(container, format: :opengraph)
      expect(response.body).to include("Garage")
    end

    it "doesn't show what's inside" do
      get item_path(container, format: :opengraph)
      expect(response.body).not_to include("Secret stash")
    end

    it "doesn't show the account" do
      get item_path(container, format: :opengraph)
      expect(response.body).not_to include(ERB::Util.html_escape(account.name))
    end
  end

  describe "GET /items/:id when signed out" do
    before { delete session_path }

    it "asks people to log in" do
      get item_path(item)
      expect(response).to have_http_status(:unauthorized)
    end

    it "asks clients that accept anything to log in" do
      get item_path(item), headers: { "Accept" => "*/*" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /items/:id" do
    it "updates the item" do
      patch item_path(item), params: { item: { name: "Renamed" } }
      expect(item.reload.name).to eq("Renamed")
    end

    it "moves the item into a container" do
      patch item_path(item), params: { item: { name: item.name, parent_id: container.id } }
      expect(item.reload.parent).to eq(container)
    end

    it "won't move the item into another account's container" do
      patch item_path(item), params: { item: { name: item.name, parent_id: other_item.id } }
      expect(item.reload.parent).to be_nil
    end

    it "says why the item couldn't be moved" do
      patch item_path(item), params: { item: { name: item.name, parent_id: other_item.id } }
      expect(Nokogiri::HTML5(response.body).css("[role=alert]").text).to eq("Must be in the same account")
    end

    it "won't change the item's account" do
      patch item_path(item), params: { item: { name: "Renamed", account_id: other_item.account_id } }
      expect(item.reload.account).to eq(account)
    end

    it "shows the form again when it's invalid" do
      patch item_path(item), params: { item: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden in another account" do
      patch item_path(other_item), params: { item: { name: "Mine now" } }
      expect(other_item.reload.name).to eq("Theirs")
    end
  end

  describe "DELETE /items/:id" do
    it "deletes the item" do
      item
      expect { delete item_path(item) }.to change(Item, :count).by(-1)
    end

    it "goes back to the container" do
      item.update!(parent: container)
      delete item_path(item)
      expect(response).to redirect_to(item_path(container))
    end

    it "is forbidden in another account" do
      other_item
      expect { delete item_path(other_item) }.not_to change(Item, :count)
    end
  end

  describe "adding items to an account" do
    it "adds the item" do
      expect { post account_items_path(account), params: { item: { name: "Lantern", container: "false" } } }
        .to change(account.items, :count).by(1)
    end

    it "sends values that tell items and containers apart" do
      get new_account_item_path(account)
      options = Nokogiri::HTML5(response.body).css("select[name='item[container]'] option")
      expect(options.to_h { [ it.text, it["value"] ] }).to eq("Item" => "false", "Container" => "true")
    end

    it "links to the item that was added" do
      post account_items_path(account), params: { item: { name: "Lantern" } }
      follow_redirect!
      expect(response.body).to include("Lantern created")
    end

    it "keeps adding containers after adding one" do
      post account_items_path(account), params: { item: { name: "Shelf", container: "true" } }
      follow_redirect!
      expect(Nokogiri::HTML5(response.body).at_css("select[name='item[container]'] option[selected]")["value"]).to eq("true")
    end

    it "says why an item couldn't be added" do
      post account_items_path(account), params: { item: { name: "" } }
      expect(response.body).to include("Name can&#39;t be blank")
    end

    it "is forbidden in another account" do
      expect { post account_items_path(other_item.account), params: { item: { name: "Lantern" } } }
        .not_to change { other_item.account.items.count }
    end
  end

  describe "GET /accounts/:account_id/items" do
    before { item }

    it "lists the account's items" do
      get account_items_path(account)
      expect(response.body).to include("Beach umbrella")
    end

    it "exports the items to a spreadsheet" do
      get account_items_path(account, format: :csv)
      expect(response.body).to include("Beach umbrella,#{item_url(item)}")
    end

    it "keeps a name from running as a formula in the spreadsheet" do
      create(:item, account: account, user: user, name: "=HYPERLINK(\"http://example.com\")")
      get account_items_path(account, format: :csv)
      expect(response.body).to include("'=HYPERLINK")
    end

    it "is forbidden in another account" do
      get account_items_path(other_item.account)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "adding items to a container" do
    it "adds the item to the container" do
      post item_children_path(container), params: { item: { name: "Lantern" } }
      expect(container.children.pluck(:name)).to eq([ "Lantern" ])
    end

    it "is forbidden in another account" do
      expect { post item_children_path(other_item), params: { item: { name: "Lantern" } } }
        .not_to change { Item.where(parent: other_item).count }
    end
  end

  describe "searching" do
    before { item }

    it "finds items in an account" do
      get account_search_path(account, search: "umbrella")
      expect(response.body).to include("Beach umbrella")
    end

    it "finds items in a container" do
      item.update!(parent: container)
      get item_search_path(container, search: "umbrella")
      expect(response.body).to include("Beach umbrella")
    end

    it "is forbidden in another account" do
      get account_search_path(other_item.account, search: "Theirs")
      expect(response).to have_http_status(:forbidden)
    end
  end
end
