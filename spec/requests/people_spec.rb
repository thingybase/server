require "rails_helper"

RSpec.describe "People", type: :request do
  let(:owner) { create(:user) }
  let(:account) { create(:account, user: owner) }
  let(:member) { create(:member, account: account) }
  let(:stranger) { create(:user) }
  let(:invitation) { create(:invitation, account: account, user: owner, email: "friend@example.com") }
  let(:member_request) { create(:member_request, account: account, user: stranger) }
  let(:emails) { ActionMailer::Base.deliveries }

  describe "GET /accounts/:account_id/people" do
    it "links to the review of a pending request" do
      member_request
      sign_in owner
      get account_people_path(account)
      expect(response.body).to include(new_member_request_review_path(member_request))
    end

    it "is forbidden for members" do
      sign_in member.user
      get account_people_path(account)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "removing a member" do
    it "is allowed for the owner" do
      sign_in owner
      delete member_path(member)
      expect(Member.exists?(member.id)).to be(false)
    end

    it "lets members leave" do
      sign_in member.user
      delete member_path(member)
      expect(response).to redirect_to(accounts_url)
    end

    it "is forbidden for other members" do
      sign_in create(:member, account: account).user
      delete member_path(member)
      expect(Member.exists?(member.id)).to be(true)
    end
  end

  describe "inviting somebody" do
    it "previews the invitation" do
      sign_in owner
      post account_invitations_path(account), params: { invitation: { email: "friend@example.com", name: "Friend" } }
      expect(response).to redirect_to(invitation_url(account.invitations.last))
    end

    it "shows the form again when it's invalid" do
      sign_in owner
      post account_invitations_path(account), params: { invitation: { email: "nope" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is forbidden for members" do
      sign_in member.user
      expect { post account_invitations_path(account), params: { invitation: { email: "friend@example.com" } } }
        .not_to change(Invitation, :count)
    end

    it "sends the invitation" do
      sign_in owner
      put invitation_email_path(invitation)
      expect(emails.last.to).to eq([ "friend@example.com" ])
    end

    it "won't send another account's invitation" do
      sign_in stranger
      expect { put invitation_email_path(invitation) }.not_to change(emails, :count)
    end

    it "updates the invitation" do
      sign_in owner
      patch invitation_path(invitation), params: { invitation: { email: "new@example.com", name: "Friend" } }
      expect(invitation.reload.email).to eq("new@example.com")
    end

    it "deletes the invitation" do
      sign_in owner
      delete invitation_path(invitation)
      expect(Invitation.exists?(invitation.id)).to be(false)
    end

    it "is hidden from other people" do
      sign_in stranger
      get invitation_path(invitation)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "answering an invitation" do
    def respond(status, token: invitation.token)
      post invitation_response_path(invitation), params: { invitation_response: { status: status, token: token } }
    end

    it "opens from the link in the email" do
      sign_in stranger
      get new_invitation_response_path(invitation, token: invitation.token)
      expect(response).to have_http_status(:ok)
    end

    it "asks people to log in, then comes back" do
      get new_invitation_response_path(invitation, token: invitation.token)
      sign_in stranger
      expect(response).to redirect_to(new_invitation_response_url(invitation, token: invitation.token))
    end

    it "joins the account" do
      sign_in stranger
      respond "accept"
      expect(account.users).to include(stranger)
    end

    it "doesn't join after declining" do
      sign_in stranger
      respond "decline"
      expect(account.users).not_to include(stranger)
    end

    it "shows the form again for an unknown answer" do
      sign_in stranger
      respond "maybe"
      expect(response).to have_http_status(:unprocessable_content)
    end

    [ nil, "", "wrong" ].each do |token|
      it "is forbidden with the token #{token.inspect}" do
        sign_in stranger
        respond "accept", token: token
        expect(account.users).not_to include(stranger)
      end
    end

    it "can't be opened without the token" do
      sign_in stranger
      get new_invitation_response_path(invitation)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "asking to join" do
    before { sign_in stranger }

    it "emails the owner" do
      post account_member_requests_path(account)
      expect(emails.last.to).to eq([ owner.email ])
    end

    it "only asks once" do
      member_request
      expect { post account_member_requests_path(account) }.not_to change(emails, :count)
    end

    it "doesn't add the person to the account" do
      post account_member_requests_path(account)
      expect(account.users).not_to include(stranger)
    end
  end

  describe "reviewing a request to join" do
    it "adds the person to the account" do
      sign_in owner
      post member_request_review_path(member_request), params: { member_review: { status: "accept" } }
      expect(account.users).to include(stranger)
    end

    it "emails the person" do
      sign_in owner
      post member_request_review_path(member_request), params: { member_review: { status: "accept" } }
      expect(emails.last.to).to eq([ stranger.email ])
    end

    it "doesn't add people who are declined" do
      sign_in owner
      post member_request_review_path(member_request), params: { member_review: { status: "decline" } }
      expect(account.users).not_to include(stranger)
    end

    it "won't let people approve themselves" do
      sign_in stranger
      post member_request_review_path(member_request), params: { member_review: { status: "accept" } }
      expect(account.users).not_to include(stranger)
    end
  end
end
