require "rails_helper"

RSpec.describe ApplicationMailer, type: :mailer do
  let(:user) { create(:user, name: "Sam") }
  let(:account) { create(:account, user: user, name: "Home") }
  let(:friend) { create(:user, name: "Ash") }

  def links(mail) = Nokogiri::HTML5(mail.body.to_s).css("a").map { it["href"] }

  describe "MemberRequestMailer" do
    let(:member_request) { create(:member_request, account: account, user: friend) }

    it "sends the owner a link to review the request" do
      mail = MemberRequestMailer.account_request_email(member_request)
      expect(links(mail)).to include(end_with("/member_requests/#{member_request.id}/review/new"))
    end

    it "asks the owner" do
      expect(MemberRequestMailer.account_request_email(member_request).to).to eq([ user.email ])
    end

    it "sends the new member a link to the account" do
      member = create(:member, account: account, user: friend)
      expect(links(MemberRequestMailer.account_approval_email(member, user))).to include(end_with("/accounts/#{account.uid}"))
    end
  end

  describe "InvitationMailer" do
    let(:invitation) { create(:invitation, account: account, user: user) }

    it "sends a link with the secret token" do
      expect(links(InvitationMailer.account_invitation_email(invitation)))
        .to include(end_with("/invitations/#{invitation.id}/response/new?token=#{invitation.token}"))
    end
  end

  describe "AccountTemplateMailer" do
    let(:mailer) { AccountTemplateMailer.with(account: account) }

    it "links to help" do
      expect(links(mailer.home_welcome_email)).to include(end_with("/help/printers"))
    end

    it "has a link for family to join" do
      expect(links(mailer.home_invite_users_email)).to include(end_with("/accounts/#{account.uid}/member_requests/new"))
    end

    it "is signed by Thingybase" do
      expect(mailer.home_welcome_email.body.to_s).to include("Cheers,")
    end
  end
end
