class InvitationsController < AccountController
  before_action do
    @invitation = Invitation.find(params[:id])
    @account = @invitation.account
    authorize @invitation
  end

  class View < Views::Dashboard
    attr_accessor :invitation

    def icon = "mailer"
    def navigation_key = "People"
  end

  class Show < View
    def title = "Preview invitation email"
    def subtitle = "If everything looks good, send it and the person can join the account"

    def view_template
      email = InvitationMailer.account_invitation_email(@invitation)

      div(class: "card bg-base-200") do
        div(class: "card-body") do
          p { "To: #{email.to.to_sentence}" }
          p { "From: #{email.from.to_sentence}" }
          hr
          div(class: "prose") { raw safe(Nokogiri::HTML(email.body.to_s).at_css("body").inner_html) }
        end
      end

      div(class: "flex flex-row gap-2") do
        a(href: invitation_email_path(@invitation), data_turbo_method: :put, class: "btn btn-primary") { "Send invitation" }
        edit(@invitation, class: "btn") { "Edit" }
        delete(@invitation, confirm: "Are you sure?", class: "btn btn-outline") { "Delete" }
      end
    end
  end

  class Form < DataForm
    def view_template
      TextField :email, type: :email
      TextField :name
      Submit { "Save" }
    end
  end

  class Edit < View
    def title = "Edit invitation"

    def view_template
      render Form.new(@invitation)
    end
  end

  def update
    if save Form.new(@invitation)
      redirect_to @invitation, notice: "Invitation updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @invitation.destroy
    redirect_to account_people_url(@account), notice: "Invitation deleted"
  end
end
