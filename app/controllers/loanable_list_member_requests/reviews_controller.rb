module LoanableListMemberRequests
  # Lets an account's owner decide if somebody can see a borrowing list.
  class ReviewsController < AccountController
    before_action do
      @member_request = LoanableListMemberRequest.find(params[:loanable_list_member_request_id])
      @account = @member_request.account
      @member_review = LoanableListMemberReview.new(loanable_list_member_request: @member_request)
      authorize @member_review, :create?
    end

    class New < Views::Dashboard
      attr_accessor :member_review

      def title = "#{@member_review.name} would like to access #{@member_review.loanable_list.name}"
      def subtitle = "If the request is approved, #{@member_review.name} will be able to see items on the borrowing list"
      def navigation_key = "Borrowing"

      def view_template
        DataView @member_review do |it|
          it.field(:name)
          it.field(:email)
          it.field(:created_at)
        end

        render DecisionForm.new(@member_review)
      end
    end

    def create
      if !save(DecisionForm.new(@member_review))
        unprocessable New
      elsif @member_review.accepted?
        LoanableListMailer.approval_email(@member_review.loanable_list_member, current_user).deliver_now if @member_review.loanable_list_member
        redirect_to loanable_list_members_url(@member_review.loanable_list), notice: "Person added to list"
      else
        redirect_to loanable_list_members_url(@member_review.loanable_list), notice: "Person not added to list"
      end
    end
  end
end
