module Invitations
  # Sends an invitation to the person it's for.
  class EmailsController < AccountController
    before_action do
      @invitation = Invitation.find(params[:invitation_id])
      @account = @invitation.account
      authorize @invitation, :email?
    end

    def update
      InvitationMailer.account_invitation_email(@invitation).deliver_now
      redirect_to account_people_url(@account), notice: "Invitation sent to #{@invitation.email}"
    end
  end
end
