module Invitations
  # Where people land from the link in their invitation email.
  class ResponsesController < SuperviewController
    before_action do
      @invitation = Invitation.find(params[:invitation_id])
      @invitation_response = InvitationResponse.new(invitation: @invitation, user: current_user, token:)
      authorize @invitation_response, :create?
      authorize_token
    end

    class Form < DecisionForm
      def view_template
        super do
          render field(:token).hidden
        end
      end
    end

    class New < Views::Focused
      attr_accessor :invitation, :invitation_response

      def title = "Accept account invitation"
      def subtitle = "#{@invitation.user.name} has invited you to join the #{@invitation.account.name} account"

      def view_template
        render Form.new(@invitation_response, accept: "Accept invitation", decline: "Decline invitation")
      end
    end

    def create
      if !save(Form.new(@invitation_response))
        unprocessable New
      elsif @invitation_response.accepted?
        redirect_to @invitation.account, notice: "Invitation accepted"
      else
        redirect_to accounts_url, notice: "Invitation declined"
      end
    end

    private
      def token
        params[:token] || params.dig(:invitation_response, :token)
      end

      # Invitation ids are easy to guess, so only people with the secret token from the
      # email, or the account's owner, get any further.
      def authorize_token
        return if ActiveSupport::SecurityUtils.secure_compare(token.to_s, @invitation.token)

        authorize @invitation, :show?
      end

      # Go straight to signing in, then come back here.
      def access_denied
        redirect_to new_session_url
      end
  end
end
