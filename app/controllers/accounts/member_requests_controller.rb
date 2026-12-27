module Accounts
  # Where people land from an account's invitation link. Anybody with the link can ask to
  # join, then the account's owner reviews it.
  class MemberRequestsController < SuperviewController
    before_action do
      @account = Account.find_resource(params[:account_id])
      @member_request = MemberRequest.find_or_initialize_by(account: @account, user: current_user)
      authorize @member_request
    end

    class New < Views::Focused
      attr_accessor :member_request

      def title = "Join account"
      def subtitle = "We'll email the account owner and ask them to add you to their account"

      def view_template
        render Components::RequestToJoin.new(@member_request.account)
      end
    end

    def create
      if @member_request.new_record?
        @member_request.save!
        MemberRequestMailer.account_request_email(@member_request).deliver_now
      end

      redirect_to @member_request
    end

    private
      # Go straight to signing in, then come back here.
      def access_denied
        redirect_to new_session_url
      end
  end
end
