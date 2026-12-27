class MembersController < AccountController
  before_action do
    @member = Member.find(params[:id])
    @account = @member.account
    authorize @member
  end

  class Show < Views::Dashboard
    attr_accessor :member

    def title = @member.name
    def subtitle = "#{@account.name} team member"
    def icon = "basketball-jersey"
    def navigation_key = "People"

    def view_template
      DataView @member do |it|
        it.field(:name)
        it.field(:created_at)
      end

      div do
        delete(@member, confirm: "Are you sure?", class: "btn btn-outline") { "Remove member" }
      end
    end
  end

  def destroy
    @member.destroy
    # Members can remove themselves, but only the owner can see the people page.
    redirect_to policy(@account).edit? ? account_people_url(@account) : accounts_url, notice: "Member removed"
  end
end
