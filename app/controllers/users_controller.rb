class UsersController < SuperviewController
  before_action do
    @user = User.find(params[:id])
    authorize @user
  end

  class Show < Views::Focused
    include Components::Shortcuts

    attr_accessor :user

    def title = @user.name
    def subtitle = "How you appear in Thingybase"

    def view_template
      DataView @user do |it|
        it.field(:name)
        it.field(:email)
      end

      div { LinkButton(edit_user_path(@user)) { "Edit profile" } }
    end
  end

  class Form < DataForm
    def view_template
      TextField :name
      # An email is how somebody signs in, so it only changes by proving they get mail there.

      div(class: "flex flex-row items-center gap-4") do
        Submit { "Save profile" }
        a(href: user_path(model)) { "Back to profile" }
      end
    end
  end

  class Edit < Views::Focused
    attr_accessor :user

    def title = "Edit profile"

    def view_template
      render Form.new(@user)
    end
  end

  def update
    if save Form.new(@user)
      redirect_to action: :show
    else
      unprocessable Edit
    end
  end
end
