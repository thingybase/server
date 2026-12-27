class ApplicationMailer < ActionMailer::Base
  default from: %("Thingybase" <website@thingybase.com>)
  layout "mailer"

  private
    # Sends an email with a Phlex view.
    def mail_view(view, **)
      mail(**) do |format|
        format.html { render view }
      end
    end
end
