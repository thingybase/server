module LoanableLists
  # Where people land from a list's invitation link. Anybody with the link can ask to see the
  # list, then the account's owner reviews it.
  class LoanableListMemberRequestsController < SuperviewController
    before_action do
      @loanable_list = LoanableList.find_resource(params[:loanable_list_id])
      @member_request = LoanableListMemberRequest.find_or_initialize_by(loanable_list: @loanable_list, user: current_user)
      authorize @member_request
      redirect_to @loanable_list if policy(@loanable_list).show?
    end

    class New < Views::Focused
      attr_accessor :loanable_list

      def title = "View #{@loanable_list.name}"
      def subtitle = "We'll email the owner of this list and ask them if you can view it"
      def icon = "heart"

      def view_template
        a(href: loanable_list_access_request_path(@loanable_list), data_turbo_method: :post, class: "btn btn-primary self-start") { "Request to view list" }
      end
    end

    def create
      if @member_request.new_record?
        @member_request.save!
        LoanableListMailer.request_email(@member_request).deliver_now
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
