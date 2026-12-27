class MemberRequestsController < SuperviewController
  before_action do
    @member_request = MemberRequest.find(params[:id])
    authorize @member_request
  end

  class Show < Views::Focused
    def title = "Waiting for approval"
    def subtitle = "We emailed the account owner your request"
    def icon = "champagne-bottle"

    def view_template
      p { "Once the account owner approves your request, we'll send you an email with instructions on how to access the account. Until then, hang tight." }
    end
  end
end
