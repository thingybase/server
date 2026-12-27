class InvitationMailer < ApplicationMailer
  def account_invitation_email(invitation)
    mail_view Views::InvitationMailer::Invitation.new(invitation),
      to: invitation.email,
      subject: "Invitation from #{invitation.user.name} to join Thingybase"
  end
end
