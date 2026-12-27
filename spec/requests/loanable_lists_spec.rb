require "rails_helper"

RSpec.describe "Borrowing lists", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:list) { create(:loanable_list, account: account, user: user, name: "Tools") }
  let(:drill) { create(:item, account: account, user: user, name: "Drill") }
  let(:loanable) { create(:loanable_item, loanable_list: list, item: drill, account: account, user: user) }
  let(:friend) { create(:user, name: "Ash") }
  let(:member_request) { create(:loanable_list_member_request, loanable_list: list, user: friend) }
  let(:stranger) { create(:user) }
  let(:emails) { ActionMailer::Base.deliveries }

  before do
    sign_in user
    emails.clear
  end

  describe "creating a list" do
    it "creates it" do
      post account_loanable_list_path(account)
      expect(response).to redirect_to(loanable_list_path(account.reload.loanable_list))
    end

    it "goes to the list from the sidebar" do
      list
      get account_loanable_list_path(account)
      expect(response).to redirect_to(loanable_list_path(list))
    end

    it "is only for the account's owner" do
      sign_in account.add_user(friend)
      expect { post account_loanable_list_path(account) }.not_to change(LoanableList, :count)
    end

    it "is forbidden in another account" do
      sign_in stranger
      post account_loanable_list_path(account)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /loanable_lists/:id" do
    before { loanable }

    it "shows what can be borrowed" do
      get loanable_list_path(list)
      expect(response.body).to include("Drill")
    end

    it "shows people it's shared with what they can borrow" do
      sign_in list.add_user(friend)
      get loanable_list_path(list)
      expect(response.body).to include("Drill")
    end

    it "doesn't show people it's shared with the account" do
      sign_in list.add_user(friend)
      get loanable_list_path(list)
      expect(response.body).not_to include(account_items_path(account))
    end

    it "is forbidden to everybody else" do
      sign_in stranger
      get loanable_list_path(list)
      expect(response).to have_http_status(:forbidden)
    end

    it "asks people to log in" do
      delete session_path
      get loanable_list_path(list)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /loanable_lists/:id" do
    it "renames the list" do
      patch loanable_list_path(list), params: { loanable_list: { name: "Power tools" } }
      expect(list.reload.name).to eq("Power tools")
    end

    it "shows the form again when it's invalid" do
      patch loanable_list_path(list), params: { loanable_list: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden to people it's shared with" do
      sign_in list.add_user(friend)
      patch loanable_list_path(list), params: { loanable_list: { name: "Mine" } }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /loanable_lists/:id" do
    before { loanable }

    it "keeps the items" do
      expect { delete loanable_list_path(list) }.not_to change(Item, :count)
    end

    it "is forbidden to people it's shared with" do
      sign_in list.add_user(friend)
      expect { delete loanable_list_path(list) }.not_to change(LoanableList, :count)
    end
  end

  describe "loaning an item" do
    it "adds it to the list" do
      list
      post item_loanable_path(drill)
      expect(list.items).to eq([ drill ])
    end

    it "says why a container can't be loaned" do
      list
      post item_loanable_path(create(:item, account: account, user: user, container: true))
      expect(response.body).to include("must not be a container")
    end

    it "offers to create a list first" do
      post item_loanable_path(drill)
      expect(response).to redirect_to(new_account_loanable_list_path(account))
    end

    it "is forbidden in another account" do
      list
      sign_in stranger
      post item_loanable_path(drill)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "items on the list" do
    it "sends people it's shared with to the list" do
      sign_in list.add_user(friend)
      get loanable_item_path(loanable)
      expect(response).to redirect_to(loanable_list_path(list))
    end

    it "takes the item off of the list" do
      delete loanable_item_path(loanable)
      expect(list.reload.items).to be_empty
    end

    it "is forbidden to people it's shared with" do
      sign_in list.add_user(friend)
      delete loanable_item_path(loanable)
      expect(response).to have_http_status(:forbidden)
    end

    it "lets the item be deleted" do
      loanable
      delete item_path(drill)
      expect(Item.exists?(drill.id)).to be(false)
    end
  end

  describe "sharing the list" do
    it "has a link to share" do
      get new_loanable_list_member_path(list)
      expect(response.body).to include(new_loanable_list_access_request_url(list))
    end

    it "lists the people it's shared with" do
      list.add_user(friend)
      get loanable_list_members_path(list)
      expect(response.body).to include("Ash", "Remove")
    end

    it "doesn't show people it's shared with who else it's shared with" do
      sign_in list.add_user(friend)
      get loanable_list_members_path(list)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "asking to see the list" do
    before { sign_in friend }

    it "emails the owner" do
      post loanable_list_access_request_path(list)
      expect(emails.map(&:to)).to eq([ [ user.email ] ])
    end

    it "only asks once" do
      2.times { post loanable_list_access_request_path(list) }
      expect(emails.size).to eq(1)
    end

    it "says to wait" do
      post loanable_list_access_request_path(list)
      follow_redirect!
      expect(response.body).to include("Waiting for approval")
    end

    it "doesn't show the list" do
      post loanable_list_access_request_path(list)
      get loanable_list_path(list)
      expect(response).to have_http_status(:forbidden)
    end

    it "goes to the list for people who can already see it" do
      list.add_user(friend)
      get new_loanable_list_access_request_path(list)
      expect(response).to redirect_to(loanable_list_path(list))
    end

    it "signs people in first" do
      delete session_path
      get new_loanable_list_access_request_path(list)
      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "reviewing a request" do
    def review(status)
      post loanable_list_member_request_review_path(member_request), params: { loanable_list_member_review: { status: status } }
    end

    it "shares the list" do
      review "accept"
      expect(list.users).to eq([ friend ])
    end

    it "emails the person a link to the list" do
      review "accept"
      expect(emails.last.body.to_s).to include(loanable_list_path(list))
    end

    it "doesn't share the list when it's declined" do
      review "decline"
      expect(list.users).to be_empty
    end

    it "is forbidden to the person who asked" do
      member_request
      sign_in friend
      review "accept"
      expect(list.users).to be_empty
    end
  end

  describe "removing somebody" do
    let!(:membership) { list.members.create!(user: friend) }

    it "stops sharing the list" do
      delete loanable_list_member_path(membership)
      expect(list.users).to be_empty
    end

    it "lets people remove themselves" do
      sign_in friend
      delete loanable_list_member_path(membership)
      expect(response).to redirect_to(accounts_path)
    end

    it "is forbidden to everybody else" do
      sign_in stranger
      delete loanable_list_member_path(membership)
      expect(list.users).to eq([ friend ])
    end
  end

  describe "deleting something that things are being moved into" do
    before { create(:movement, account: account, user: user, move: create(:move, account: account, user: user), origin: drill, destination: box) }

    let(:box) { create(:item, account: account, user: user, container: true) }

    it "explains that it can't be deleted" do
      delete item_path(box)
      expect(flash[:alert]).to include("Nothing was deleted")
    end

    it "doesn't delete any of the selected items" do
      expect { post account_items_batches_path(account), params: { batch: { action: "delete", uids: [ drill.uid, box.uid ] } } }
        .not_to change { Item.exists?(box.id) }
    end
  end
end
