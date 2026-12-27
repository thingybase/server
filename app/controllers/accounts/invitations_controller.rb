module Accounts
  class InvitationsController < BaseController
    before_action do
      @invitation = Invitation.new(account: @account, user: current_user)
      authorize @invitation, :create?
    end

    class Form < DataForm
      def view_template
        TextField :email, type: :email
        TextField :name
        Submit { "Preview invitation →" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :invitation

      def title = "Invite person to #{@account.name}"
      def subtitle = "We'll send them an email with a link to join the account"
      def icon = "mailer"
      def navigation_key = "People"

      def view_template
        render Form.new(@invitation)
      end
    end

    def create
      if save Form.new(@invitation)
        redirect_to @invitation
      else
        unprocessable New
      end
    end
  end
end
