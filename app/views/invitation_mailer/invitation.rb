# Invites somebody to an account. The link has a secret token that only they get.
class Views::InvitationMailer::Invitation < Views::Base
  def initialize(invitation)
    @invitation = invitation
  end

  def view_template
    p { "#{@invitation.user.name} has invited you to the \"#{@invitation.account.name}\" Thingybase account." }
    p do
      plain "You may accept or decline the invitation at "
      a(href: url) { url }
      plain "."
    end
  end

  def url = new_invitation_response_url(@invitation, token: @invitation.token)
end
