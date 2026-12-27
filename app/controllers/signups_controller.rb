# Asks people for their name the first time they sign in.
class SignupsController < SuperviewController
  skip_security!
  before_action :ensure_authentic_email
  before_action { @user = User.new(email: session[:authentic_email]) }

  class Form < DataForm
    def view_template
      TextField :name, hint: "People you add to your account will see you by this name."
      Submit { "Continue →" }
    end
  end

  class New < Views::Focused
    attr_accessor :user

    def title = "Welcome!"
    def subtitle = "Looks like it's your first time here so let's set up your profile"

    def view_template
      render Form.new(@user)
    end
  end

  def create
    if save Form.new(@user)
      redirect_url = access_denied_url || launch_url
      reset_session
      self.current_user = @user

      # Attribute ahoy visit to the person that just logged in.
      if visit = ahoy.visit
        visit.update user: current_user
      end

      redirect_to redirect_url
    else
      unprocessable New
    end
  end

  private
    def ensure_authentic_email
      redirect_to new_email_authentication_url if session[:authentic_email].blank?
    end
end
