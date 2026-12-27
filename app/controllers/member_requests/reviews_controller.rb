module MemberRequests
  # Lets an account's owner decide if somebody can join.
  class ReviewsController < AccountController
    before_action do
      @member_request = MemberRequest.find(params[:member_request_id])
      @account = @member_request.account
      @member_review = MemberReview.new(member_request: @member_request)
      authorize @member_review, :create?
    end

    class New < Views::Dashboard
      attr_accessor :member_review

      def title = "#{@member_review.name} would like to access #{@account.name}"
      def subtitle = "If the request is approved, #{@member_review.name} will be able to manage, search, and see all items on this account"
      def navigation_key = "People"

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
        notify_member
        redirect_to account_people_url(@account), notice: "Person added to account"
      else
        redirect_to account_people_url(@account), notice: "Person not added to account"
      end
    end

    private
      def notify_member
        return unless @member_review.member

        MemberRequestMailer.account_approval_email(@member_review.member, current_user).deliver_now
      end
  end
end
