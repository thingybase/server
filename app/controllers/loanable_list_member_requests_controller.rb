class LoanableListMemberRequestsController < SuperviewController
  before_action do
    @member_request = LoanableListMemberRequest.find(params[:id])
    authorize @member_request
  end

  class Show < Views::Focused
    def title = "Waiting for approval"
    def subtitle = "We emailed the list's owner your request"
    def icon = "champagne-bottle"

    def view_template
      p { "Once they approve your request, we'll send you an email with a link to the list. Until then, hang tight." }
    end
  end
end
